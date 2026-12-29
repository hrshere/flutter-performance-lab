# Build with --output type=local,dest=build/profiles on linux/amd64.
FROM ghcr.io/cirruslabs/flutter:3.32.8@sha256:1a9c4cebfa976b4dc4c6557727ad3083ba0fde0d3d24a969fb77ac60d30c69ac AS builder
WORKDIR /lab
ENV CI=true
COPY pubspec.* ./
RUN flutter pub get
COPY android android
COPY lib lib
RUN mkdir /profiles && \
    flutter build apk --profile --no-pub -t lib/main.dart && \
    cp build/app/outputs/flutter-apk/app-profile.apk /profiles/baseline.apk && \
    flutter build apk --profile --no-pub -t lib/main_optimized.dart && \
    cp build/app/outputs/flutter-apk/app-profile.apk /profiles/optimized.apk

FROM scratch
COPY --from=builder /profiles/ /
