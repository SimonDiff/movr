# Undrag
MacOS utility to move files and folders more easily.

Undrag adds **Move to…** to Finder. Select files or folders, choose **Move to…**, pick a folder, and they're moved there. You can get to it in four ways:

- **Keyboard shortcut:** ⌃⌘M (Control-Command-M).
- **Preview pane:** the button at the bottom of Finder's Preview pane (View > Show Preview).
- **Finder toolbar:** a button you drag in once.
- **Menus:** right-click, or Finder > Services in the menu bar.

Open Undrag to see how to set up or change each one. Undrag doesn't stay running in the background.

## Install

Needs macOS 13 or later and Apple's command line tools (`xcode-select --install`).

```sh
git clone https://github.com/SimonDiff/undrag.git
cd undrag
./scripts/install.sh
```

This builds the app and puts it in the Applications folder. To remove it, run `./scripts/uninstall.sh`. Installing also removes Movr, which is what Undrag used to be called.

The first time you move something from a protected place such as Desktop or Documents, macOS asks whether Undrag may access it.

## Changing how you open it

macOS and Finder keep these settings, so Undrag has none of its own.

- **Shortcut:** System Settings > Keyboard > Keyboard Shortcuts > Services > Files and Folders. Double-click the shortcut next to **Move to…**. The install script sets ⌃⌘M once and never puts it back if you change it.
- **Preview pane:** choose **More… > Customize…** at the bottom of the pane. If the button doesn't show up after installing, relaunch Finder.
- **Toolbar:** open Undrag and click **Show Button**, then hold ⌘ and drag **Move to…** into a Finder window's toolbar. Hold ⌘ and drag it out to remove it. The first time you click it, macOS asks whether it may control Finder, which it needs to see what you selected.

## Where the menu item appears

macOS decides this, and apps can't change it. With only a few services enabled, **Move to…** is at the bottom of the main right-click menu, below Quick Actions. With more, it moves into a **Services** submenu there. To bring it back, turn off services you don't use in System Settings > Keyboard > Keyboard Shortcuts > Services.

If it doesn't appear at all, check that it is ticked in that same list, under Files and Folders, then relaunch Finder.

The menu item is a macOS service rather than a Finder Sync extension because, since macOS Sonoma, Finder [doesn't show other apps' extension menus inside iCloud Drive](https://developer.apple.com/forums/thread/737283).

## When a name is already taken

Undrag never overwrites. It asks whether to keep both, skip that item, or stop.
