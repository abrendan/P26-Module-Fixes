# Zinwa P26 / Q25 root modules

**[Download v1.3.2](https://github.com/abrendan/P26-Module-Fixes/releases/tag/v1.3.2)** · by abrendan · [GPL v3.0](LICENSE)

For rooted Zinwa P26 and Q25 phones running **LineageOS 24 (Android 17)**. Install through KernelSU-Next, Magisk or APatch. KernelSU-Next doesn't need Hybrid Mount or another mounting module.

## Which problem do you have?

### The PIN screen closes before you can type

You wake the phone and swipe up. The PIN keypad appears, then disappears before you can finish entering your PIN. **[Wake Fix](modules/zinwa_wake_fix/README.txt)** tries to keep it open by changing how Android handles ambient display and face-down timeouts. You still need your PIN. Always-on display and screen flashes for notifications may stop working.

### The physical keyboard wakes the phone in your pocket

The screen is off, but an accidental press on a letter or the space bar lights it up. **[Keyboard Wake Fix](modules/zinwa_keyboard_wake_fix/README.txt)** tells Android to ignore ordinary typing keys as wake buttons. The power button still wakes the phone. Some firmware can wake the phone independently of Android.

### There's an empty strip below the on-screen keyboard

When the keyboard opens, a row with a down arrow and a globe takes up space at the bottom. **[Keyboard Space Fix](modules/zinwa_keyboard_space_fix/README.txt)** removes that row. It requires **gesture navigation**. Swipe back to hide the keyboard and use Settings to switch keyboards. Padding added by the keyboard app itself may remain.

## Choose your download

Want all three? Install **[All-in-One (AIO)](modules/zinwa_aio/README.txt)** on its own. Otherwise, pick just the individual fixes you need.

| Download from [release assets](https://github.com/abrendan/P26-Module-Fixes/releases/tag/v1.3.2) | Includes |
| --- | --- |
| [abrendan_AIO_P26_fixes.zip](https://github.com/abrendan/P26-Module-Fixes/releases/download/v1.3.2/abrendan_AIO_P26_fixes.zip) | All three fixes |
| [abrendan_P26_wake_fix.zip](https://github.com/abrendan/P26-Module-Fixes/releases/download/v1.3.2/abrendan_P26_wake_fix.zip) | PIN screen only (unchanged v1.3) |
| [abrendan_P26_keyboard_wake_fix.zip](https://github.com/abrendan/P26-Module-Fixes/releases/download/v1.3.2/abrendan_P26_keyboard_wake_fix.zip) | Physical keyboard only |
| [abrendan_P26_keyboard_space_fix.zip](https://github.com/abrendan/P26-Module-Fixes/releases/download/v1.3.2/abrendan_P26_keyboard_space_fix.zip) | On-screen keyboard only |

## Install or update

1. For AIO or Keyboard Space Fix, enable gesture navigation and disable other modules that change the navigation bar. Keep a recovery method available before installing root modules.
2. In your root manager, open **Modules** and select the downloaded ZIP. Don't extract it, flash it in recovery or use GitHub's **Source code** archive.
3. Reboot the phone fully. The fixes start automatically.

**Updating the same module?** Install the new ZIP over the old one and reboot. **Switching between AIO and individual modules?** Remove the old selection and reboot before installing the new one. Never combine AIO with individual modules.

## Check the result

On AIO, tap **Action** after boot to see what Android loaded. Check the phone too:

- Wake the phone several times and see whether the PIN screen stays open.
- Turn the screen off, press a few letters, then check that the power button still wakes it.
- Open a text field. The strip should be gone. Action should show `0.0dip` and `true`.

**Standalone Wake Fix is different:** its Action button starts an optional 60-second proximity test that can allow accidental swipes. Read the [Wake Fix guide](modules/zinwa_wake_fix/README.txt) first and let the test finish before removing the module.

AIO was tested on a P26 with KernelSU-Next. Android loaded both keyboard changes and confirmed the power settings. The Q25 and other root managers haven't been verified in this test. If something fails, share the relevant Action output, phone model, ROM and root manager version.

## Undo the changes

Disable or remove the module and reboot. Do this before switching back to button navigation if you use AIO or Keyboard Space Fix. If the phone can't start normally, use your root manager's safe mode to disable modules.
