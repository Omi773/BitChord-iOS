# Contributing

Contributions to BitChord for iOS are welcome.

## Before you start

- Open an issue before starting a large feature or redesign.
- For small fixes and documentation updates, you can open a pull request directly.
- Keep changes focused and explain what problem they solve.

## Development setup

You need a Mac with Xcode 27.

```sh
git clone https://github.com/Omi773/BitChord-iOS.git
cd BitChord-iOS
open BitChord.xcworkspace
```

Open the `BitChord` scheme in Xcode. Configure your own signing team, bundle identifiers, and app group before running the app on a device. Do not commit signing details, credentials, or API keys.

## Build and test

Run the package tests:

```sh
scripts/kit-test.sh
```

Build the app and its extensions:

```sh
scripts/app-build.sh
```

Run the simulator test plan:

```sh
scripts/sim-test.sh
```

Tests should be reliable and work offline by default. If your change affects a feature, add or update tests where practical.

## Code style

- Follow the formatting and naming style used in nearby files.
- Keep changes limited to the work being done.
- Prefer clear, maintainable code.
- Do not add dependencies without explaining why they are needed.

## Pull requests

- Create a descriptive branch.
- Keep each pull request focused on one change.
- Explain what changed and why.
- Include screenshots for visible UI changes.
- State which tests you ran.
- Address review feedback before merging.

Pull requests should target the `main` branch.

## Licensing

The project is licensed under GPL-3.0. Contributions must be compatible with that license. Do not remove or alter existing copyright notices, license headers, or required third-party notices in source files.