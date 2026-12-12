# Blank New Tab Page

A [Google Chrome](https://www.google.com/chrome/) extension that replaces the new tab page with a blank one.

## Installation

The extension can be added to Chrome via the [Chrome Web Store](https://chrome.google.com/webstore/detail/blank-new-tab-page/ggbepbemaaocmiffjfeppcccoohjfnob).

## Screenshot

![Screenshot of Google Chrome showing a blank new tab page.](screenshot.png "Blank New Tab Page in Chrome")

## Packaging

To package the extension for the Chrome Web Store:

1. Increment `"version"` in `manifest.json` if publishing an update.
2. Create a `.zip` archive from the repository root containing only the extension files:

   ```sh
   zip -r blanknewtabpage.zip manifest.json blank.html title.js icon*.png _locales -x "*.DS_Store"
   ```

3. Upload `blanknewtabpage.zip` in the [Chrome Web Store Developer Dashboard](https://chrome.google.com/webstore/devconsole) under **Package** → **Upload new package**.

## License

[ISC](LICENSE)
