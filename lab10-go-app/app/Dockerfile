# Etape 1 : compilation
FROM golang:1.22 AS build
WORKDIR /src
COPY go.mod ./
COPY *.go ./
RUN go build -o /statusd .

# Etape 2 : image finale minimale
FROM scratch
COPY --from=build /statusd /statusd
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/statusd"]
