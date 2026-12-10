FROM golang:1.22-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY main.go ./
RUN CGO_ENABLED=0 go build -o /backend .

FROM alpine:3.20
COPY --from=build /backend /backend
USER 65534
ENTRYPOINT ["/backend"]
