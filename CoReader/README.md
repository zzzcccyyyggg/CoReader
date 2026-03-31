# CoReader

SwiftUI + SwiftData MVP for private long-distance couple co-reading.

## Local setup on macOS

1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen).
2. Run `xcodegen generate` inside [`/C:/Users/zz2cc/Documents/Playground/CoReader`](/C:/Users/zz2cc/Documents/Playground/CoReader).
3. Open the generated `CoReader.xcodeproj`.
4. Build and run the `CoReaderApp` scheme on an iPhone simulator with iOS 17+.

## Included slices

- App shell with 4 tabs and per-tab navigation stacks
- SwiftData entities and local repositories
- TXT import + parser flow
- Library, Book Detail, Reader, Shared Timeline, and Profile screens
- Paragraph-level highlight, note, shared message, and reply flow
- Unit tests for parser, reading progress, annotation repository, and a smoke flow

## Current limits

- This workspace was implemented from Windows, so the project file was scaffolded via `project.yml` instead of generating and validating an `.xcodeproj` locally.
- Real multi-device sync, push notifications, and backend invite flow are intentionally left as future work.
