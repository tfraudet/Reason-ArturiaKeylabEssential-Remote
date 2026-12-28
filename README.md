# Reason-ArturiaKeylabEssential-Remote

Remote is the Propellerheadʼs protocol for communication between hardware control surfaces and [Reason Studio](https://www.reasonstudios.com/fr/reason) application. This project provides Reason remote scripts for the **DAW Command Center** surface of the Arturia Keylab Essential keyboard and the **keyboard** itself (pads, encoders and faders sections).

Have a look to the [documentation](https://tfraudet.github.io/Reason-ArturiaKeylabEssential-Remote/) for scripts installation & understand the keyboard mapping with the differents devices (instruments, players, effects, utilities)

![Arturia Keylab Essential Logo](https://medias.arturia.net/images/products/keylab-essential/keylab-essential-image.png)

## Installation

* [Install Reason remote scripts for Arturia Keylab Essential](./docs/index.md)

## Mapping between Arturia control surfaces and Reason

* [DAW commands & Master Section mapping](./docs/daw-mapping.md)
* [Instruments mapping](./docs/instruments-mapping.md)
* [Effects mapping](./docs/effects-mapping.md)
* [Utilities mapping](./docs/utilities-mapping.md)
* [Players mapping](./docs/players-mapping.md)

## Resources on Remote

* [Propellerhead Control Remote Tutorial](https://www.reasonstudios.com/blog/control-remote)
* [Reason Remoter](http://www.reasonremoter.uk/)
* [Hacking Remote Files in Reason](https://www.soundonsound.com/techniques/hacking-remote-files-reason)
* [Collection of Remote Templates for Propellerhead's Reason Rack Extensions](https://github.com/LividInstruments/Reason_RE_Remote_Templates)

## Other links

* [Markdown guide](https://guides.github.com/pdfs/markdown-cheatsheet-online.pdf)
* [Create TOC for GitHub markdown files](https://imthenachoman.github.io/nGitHubTOC/)
* [LUA 5.0 documentation](http://www.lua.org/manual/5.0/.)
* [LUA Script tutorial](https://wxlua.developpez.com/tutoriels/lua/general/cours-complet/)
* [Midi reference tables](https://www.midi.org/specifications-old/category/reference-tables)
* [Arturia Keylab Essential](https://www.arturia.com/support/keylab-essential-start)

## History

* [Changelog](./CHANGELOG.md)

## Development

The codecs are tested without Reason, using a simulation of the Remote host. Reason runs them with Lua 5.0, so avoid newer syntax such as `#` and `%`.

```bash
lua tests/run.lua
python3 tools/lint_remotemap.py
```

To build the macOS installer in `dist/` (the version comes from `Keylab61 Essential.luacodec`):

```bash
installer/mac/build.sh
```

The Remote SDK also provides the *CodecTest* application, to load a codec and validate a remote map.

## Star History

[![Star History Chart](https://api.star-history.com/svg?repos=tfraudet/Reason-ArturiaKeylabEssential-Remote&type=Date)](https://star-history.com/#tfraudet/Reason-ArturiaKeylabEssential-Remote&Date)
