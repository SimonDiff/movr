# movr
MacOS utility to move files and folders more easily.

Movr adds **Move to…** to the menu you get when you right-click files or folders in Finder. Pick a folder and the selected items are moved there.

## Install

Needs macOS 13 or later and Apple's command line tools (`xcode-select --install`).

```sh
git clone https://github.com/SimonDiff/movr.git
cd movr
./scripts/install.sh
```

This builds the app and puts it in the Applications folder. To remove it, run `./scripts/uninstall.sh`.

The first time you move something from a protected place such as Desktop or Documents, macOS asks whether Movr may access it.

## Where the menu item appears

macOS decides this, and apps can't change it. With only a few services enabled, **Move to…** is at the bottom of the main right-click menu, below Quick Actions. With more, it moves into a **Services** submenu there. To bring it back, turn off services you don't use in System Settings > Keyboard > Keyboard Shortcuts > Services.

If it doesn't appear at all, check that it is ticked in that same list, under Files and Folders, then relaunch Finder.

Movr uses a macOS service rather than a Finder extension because, since macOS Sonoma, Finder [doesn't show other apps' extension menus inside iCloud Drive](https://developer.apple.com/forums/thread/737283).

## When a name is already taken

Movr never overwrites. It asks whether to keep both, skip that item, or stop.
