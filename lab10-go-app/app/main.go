// statusd surveille des dependances HTTP et expose leur etat.
//
//	GET /healthz  le processus est vivant
//	GET /readyz   toutes les dependances repondent (sinon 503)
//	GET /status   etat detaille, en JSON
package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"sync"
	"time"
)

type Target struct {
	Name string `json:"name"`
	URL  string `json:"url"`
}

type Config struct {
	TimeoutSeconds  int      `json:"timeout_seconds"`
	IntervalSeconds int      `json:"interval_seconds"`
	Targets         []Target `json:"targets"`
}

type Result struct {
	Name      string `json:"name"`
	URL       string `json:"url"`
	Up        bool   `json:"up"`
	LatencyMs int64  `json:"latency_ms"`
	Error     string `json:"error,omitempty"`
}

type Checker struct {
	cfg    Config
	client *http.Client

	mu      sync.RWMutex
	results []Result
	checked bool
}

func loadConfig(path string) (Config, error) {
	var cfg Config
	data, err := os.ReadFile(path)
	if err != nil {
		return cfg, fmt.Errorf("lecture de la configuration: %w", err)
	}
	if err := json.Unmarshal(data, &cfg); err != nil {
		return cfg, fmt.Errorf("configuration invalide: %w", err)
	}
	if len(cfg.Targets) == 0 {
		return cfg, fmt.Errorf("configuration sans cible")
	}
	return cfg, nil
}

func NewChecker(cfg Config) *Checker {
	return &Checker{
		cfg:    cfg,
		client: &http.Client{Timeout: time.Duration(cfg.TimeoutSeconds)},
	}
}

func (c *Checker) checkOnce() {
	results := make([]Result, 0, len(c.cfg.Targets))
	for _, t := range c.cfg.Targets {
		start := time.Now()
		r := Result{Name: t.Name, URL: t.URL}
		resp, err := c.client.Get(t.URL)
		r.LatencyMs = time.Since(start).Milliseconds()
		if err != nil {
			r.Error = err.Error()
		} else {
			resp.Body.Close()
			r.Up = resp.StatusCode == http.StatusOK
			if !r.Up {
				r.Error = fmt.Sprintf("code HTTP %d", resp.StatusCode)
			}
		}
		if r.Up {
			log.Printf("check %s: ok (%d ms)", t.Name, r.LatencyMs)
		} else {
			log.Printf("check %s: KO: %s", t.Name, r.Error)
		}
		results = append(results, r)
	}

	c.mu.Lock()
	c.results = results
	c.checked = true
	c.mu.Unlock()
}

func (c *Checker) Run() {
	interval := time.Duration(c.cfg.IntervalSeconds) * time.Second
	if interval <= 0 {
		interval = 5 * time.Second
	}
	for {
		c.checkOnce()
		time.Sleep(interval)
	}
}

func (c *Checker) snapshot() ([]Result, bool) {
	c.mu.RLock()
	defer c.mu.RUnlock()
	out := make([]Result, len(c.results))
	copy(out, c.results)
	allUp := c.checked
	for _, r := range out {
		if !r.Up {
			allUp = false
		}
	}
	return out, allUp
}

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	configFile := os.Getenv("CONFIG_FILE")
	if configFile == "" {
		configFile = "/etc/statusd/config.json"
	}

	cfg, err := loadConfig(configFile)
	if err != nil {
		log.Fatalf("demarrage impossible: %v", err)
	}
	log.Printf("configuration chargee depuis %s : %d cible(s)", configFile, len(cfg.Targets))

	checker := NewChecker(cfg)
	go checker.Run()

	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, _ *http.Request) {
		fmt.Fprintln(w, "ok")
	})
	mux.HandleFunc("/readyz", func(w http.ResponseWriter, _ *http.Request) {
		if _, allUp := checker.snapshot(); !allUp {
			http.Error(w, "dependances indisponibles", http.StatusServiceUnavailable)
			return
		}
		fmt.Fprintln(w, "ready")
	})
	mux.HandleFunc("/status", func(w http.ResponseWriter, _ *http.Request) {
		results, allUp := checker.snapshot()
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]any{"all_up": allUp, "targets": results})
	})

	log.Printf("statusd ecoute sur :%s", port)
	log.Fatal(http.ListenAndServe(":"+port, mux))
}
