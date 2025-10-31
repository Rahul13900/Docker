FROM golang:1.25 as builder

WORKDIR /app

COPY go.mod .
COPY main.go .

RUN go build -ldflags="-s -w" -o bin main.go


FROM scratch
COPY --from=builder /app/bin /app/bin

ENTRYPOINT ["/app/bin"]
