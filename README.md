<h1>
  <a href="https://developerinsider.co/best-way-to-check-if-your-ios-app-is-running-on-a-jailbroken-phone/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/developerinsider/isJailBroken/HEAD/.github/banner-dark.png">
      <img alt="isJailBroken" src="https://raw.githubusercontent.com/developerinsider/isJailBroken/HEAD/.github/banner-light.png">
    </picture>
  </a>
</h1>

Find out with one line of Swift if your app runs on a jailbroken iPhone or iPad.

```swift
import IsJailBroken
import UIKit

if UIDevice.current.isJailBroken {
    // for example: ask for the password again
}
```

It knows today's jailbreaks, such as Dopamine and palera1n, and older ones, such as checkra1n and unc0ver. It works from iOS 13 and needs no entry in `Info.plist` or in your privacy manifest.

## Install

In Xcode, choose **File → Add Package Dependencies…** and enter this address:

```
https://github.com/developerinsider/isJailBroken
```

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/developerinsider/isJailBroken", from: "1.0.0")
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "IsJailBroken", package: "isJailBroken")
    ])
]
```

You can also copy [this one file](Sources/IsJailBroken/UIDevice+JailBroken.swift) into your project. Then leave out `import IsJailBroken`.

## See what was found

`jailBreakSigns` lists everything that does not exist on a normal device:

```swift
for sign in UIDevice.current.jailBreakSigns {
    print(sign.kind, sign.path)   // file /var/jb
}
```

| Kind | Meaning |
|---|---|
| `file` | A file, folder or link of a jailbreak, such as `/var/jb`, Cydia, Sileo or `/bin/bash` |
| `library` | A library that a jailbreak loaded into your app |
| `mount` | A volume that a jailbreak put in the place of a system folder |
| `write` | A folder outside of your app in which your app can write |

If one kind does not fit your app, leave it out:

```swift
let signs = UIDevice.current.jailBreakSigns.filter { $0.kind != .library }
```

## What it cannot do

- **It cannot find every jailbreak.** Tools such as [Shadow](https://github.com/jjolano/shadow) and [RootHide](https://github.com/roothide/Dopamine-roothide), and the option "Hide Jailbreak" in Dopamine, hide a jailbreak from apps. No check inside an app is safe from them, so use the answer as a hint.
- **It is not supported by Apple.** Its engineers [advise against such checks](https://developer.apple.com/forums/thread/66363), because they can break with a new version of iOS. For logins and payments, your server can also check with [App Attest](https://developer.apple.com/documentation/devicecheck/establishing-your-app-s-integrity) that a request comes from your real app.
- **It can find an old jailbreak.** Some files can stay on the iPhone after an iOS update. They are gone after you restore it with a computer.
- **In the simulator and on a Mac, the answer is always `false`.** A normal Mac has files such as `/bin/bash`, too.

The signs come from the source code of [Dopamine](https://github.com/opa334/Dopamine) and [palera1n](https://github.com/palera1n/palera1n), and from reports about older jailbreaks. They were not tested on a jailbroken iPhone yet. If you get a wrong answer, please [open an issue](https://github.com/developerinsider/isJailBroken/issues/new) and add the output of `jailBreakSigns`.

## Example app

Open `Example/Example.xcodeproj`, choose your team under **Signing & Capabilities**, and run the app on your iPhone.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/developerinsider/isJailBroken/HEAD/.github/example-dark.png">
  <img alt="The example app on a normal device and with the signs of a jailbreak" src="https://raw.githubusercontent.com/developerinsider/isJailBroken/HEAD/.github/example-light.png" width="640">
</picture>

## If you copied the old file

- Remove `cydia` from `LSApplicationQueriesSchemes` in your `Info.plist`. The check for `cydia://` links is gone, because any app in the App Store can register such a link. That led to wrong answers on normal iPhones.
- `isJailBroken` and `isSimulator` work as before.

## License

[MIT](LICENSE)
