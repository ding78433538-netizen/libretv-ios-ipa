# LibreTV for iPhone

A small SwiftUI/WKWebView wrapper for a self-hosted
[LibreTV](https://github.com/LibreSpark/LibreTV) server.

LibreTV itself is a server-side web application. This IPA does not embed the
LibreTV server or any video sources. On first launch, enter the URL of your
own LibreTV deployment.

## Build

GitHub Actions builds an unsigned IPA on macOS and publishes it as a release
asset.

## Install

The IPA is unsigned. Sign and install it with your own Apple ID using
Sideloadly, AltStore, or SideStore. A free Apple ID signature normally lasts
7 days.

Requirements:

- iOS 17 or later
- A reachable self-hosted LibreTV server, preferably over HTTPS
