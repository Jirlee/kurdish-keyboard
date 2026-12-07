# Contributing

Thank you for helping to improve the Kurdish United Keyboard.

## Reporting problems and ideas

Open an [issue](https://github.com/Jirlee/kurdish-keyboard/issues/new/choose). For a wrong or missing
character, name the key, the variant (`basic` or `qwertz`) and the character you expected.

Security problems are reported privately, see [SECURITY.md](SECURITY.md).

## Changing the code

Pull requests can only be opened by collaborators of this repository. If you want to contribute
a change, open an issue first and describe it.

Before a change is merged:

```bash
tests/validate.sh                                               # every variant compiles
KU_TEST_X11=1 xvfb-run -a -s "-noreset" tests/install-test.sh   # install/uninstall round trip
shellcheck install.sh uninstall.sh tests/*.sh
```

CI runs the same checks on every pull request. Pull requests are merged with **squash** or
**rebase**, so keep each pull request to one topic.

Changes for users are listed in [CHANGELOG.md](CHANGELOG.md).
