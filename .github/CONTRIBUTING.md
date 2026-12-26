# Contributing to HelpPages

Thank you for helping. Bug reports, ideas, corrections to the documentation and code are all welcome.

Everyone who takes part follows the [code of conduct](CODE_OF_CONDUCT.md), which also says how to report a problem.

## Report a bug or suggest a change

[Open an issue](https://github.com/strangemagicapps/HelpPages/issues/new/choose) and choose the form that fits. For a bug, a small help book that shows the problem is the most useful thing you can include.

Don’t open an issue for a security problem. [SECURITY.md](SECURITY.md) explains how to report one in private.

## Before you write code

For anything bigger than a small fix, open an issue first, so that we can agree on the approach before you spend time on it. A few things about HelpPages are deliberate:

- It has no package dependencies.
- It doesn’t use WebKit, so that a sandboxed app needs no network access for its help.
- It has a small public API. A new public declaration needs a reason.
- The [help book format](../Format/help-book-format.md) has its own version, because other tools can write help books too. A change to the format affects them as well.

## Set up

You need Xcode 26 or later, on macOS 26 or later. Clone the repository and open the folder in Xcode, or open `Examples/Lighthouse/Lighthouse.xcodeproj` to work on the package and the example app together.

Start with the README of the part you want to change: [HelpContent](../Sources/HelpContent/README.md) loads and checks books, and [HelpViewer](../Sources/HelpViewer/README.md) shows them. Each one lists its files, and the frameworks it must not import.

## Test

Run these from the repository’s folder:

```sh
swift build --build-tests -Xswiftc -warnings-as-errors
swift test
xcodebuild test -project Examples/Lighthouse/Lighthouse.xcodeproj -scheme Lighthouse -destination platform=macOS
xcodebuild docbuild -scheme HelpPages-Package -destination platform=macOS OTHER_DOCC_FLAGS=--warnings-as-errors
```

Every pull request runs the same checks on macOS 26 and macOS 27, so it’s fine if you can only test on one of them.

Add a test for a bug you fix or a feature you add, using Swift Testing. If a change affects how the help window looks, check it in Lighthouse and add a picture to the pull request.

## Style

- Write in British English. Names in code follow Apple’s spelling, such as `Color`.
- Keep comments and the technical documentation short and direct, with one instruction in each sentence. They follow Simplified Technical English, but don’t worry about its finer points: we can tidy the wording at review.
- Keep each file to one main type, and name the file after it.
- Use async/await rather than completion handlers.

## Pull requests

Pull requests are squash-merged, and the title of the pull request becomes the commit message on `main`. [release-please](https://github.com/googleapis/release-please) reads those messages to choose the next version and write the changelog, so every title must be a [Conventional Commit](https://www.conventionalcommits.org):

- `feat: …` for a new feature (a minor release)
- `fix: …` for a bug fix (a patch release)
- `feat!: …`, or a `BREAKING CHANGE:` footer in the description, for a change that breaks existing code or existing help books. Before 1.0, this is a minor release.
- `docs:`, `test:`, `refactor:`, `ci:` or `chore:` for a change that needs no release note

A check on each pull request enforces the title. If a pull request makes several changes, its description can list them between `BEGIN_COMMIT_OVERRIDE` and `END_COMMIT_OVERRIDE`, one Conventional Commit per line. release-please then uses that list in place of the title.

## Releases

release-please keeps a release pull request open. When a maintainer merges it, that tags the version, as `X.Y.Z` with no `v`, and publishes the release. Don’t edit the changelog or the version number by hand.

## Licence

By contributing, you agree that your contribution has the same licence as the files it changes. [The README](../README.md#licence) lists which licence covers which files.
