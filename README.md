# [yanou.dev()](https://yanou.dev)'s tweaks for jinsb

A source for [jinsb](https://github.com/34306/jinsb). In the app, open the **Sources** tab and add:

    https://raw.githubusercontent.com/YanouHD/jinsb-tweaks/main/docs

## LiveWallpaper

Animated wallpapers that pause when the iPhone locks and react on the way to the Home Screen.

- Needs "Stay without jinsb" (gear of the Log tab).
- For every device jinsb supports. Tested on an iPhone Duo, iOS 27.2.1; not yet on other devices.
- [Guide to making a background](tweaks/LiveWallpaper/GUIDE.md). Preview on a computer: `python3 preview.py`.

The retro backgrounds are redrawn from scratch after the menus of the time. They use no official asset or code, and this project is not affiliated with Sony or SEGA, who own those names.

A background adapted from a shader under a free licence keeps its author, address and licence in the `credit` field of its `config.json`.

## Adding a tweak

1. Create `tweaks/<Name>/package.json` and `tweaks/<Name>/tweak.js`
   (format: [source_template](https://github.com/34306/jinsb/tree/main/source_template)).
2. Run `python3 build.py`.
3. Commit and push.

For an update, raise `version` in `package.json`, otherwise jinsb does not offer it.
