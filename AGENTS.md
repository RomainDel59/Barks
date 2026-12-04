# Agent guidelines

Read [CONTRIBUTING.md](CONTRIBUTING.md) before contributing: it describes how to deploy, translate and release Barks, and these guidelines rely on it.

## Language

Barks is a public repository for an international audience, so everything it publishes is written in English: code, comments, documentation, commit messages, pull requests and release notes. Translations of the addon itself are the only content in another language, since their purpose is to speak that language.

## Privacy

Anything committed becomes public. Local paths and personal data therefore stay in files ignored by git, such as `.env`; the repository only holds generic examples of them.

## Releases

A release is what players see, so its notes describe the change from their point of view. Merging a pull request into `master` publishes one, using the pull request description as its notes and the pull request labels to choose its version. A pull request description is therefore written as release notes for players, and the version is never set by hand: it comes from the tags.
