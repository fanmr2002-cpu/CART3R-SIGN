# CART3R JAILBREAK — iOS SwiftUI source

This is source code for an iOS utility interface. It is not an installable IPA.

## Included
- Dark crimson CART3R dashboard
- Device model and iOS version display
- Certificate import screen for `.p12` / `.pfx`
- Local PKCS#12 identity inspection using Apple's Security framework
- Certificate subject and listed expiration date display
- IPA file picker that displays the selected filename

## Certificate handling
- The app asks for the `.p12` / `.pfx` password and reads the identity locally.
- It does not upload or persist the certificate's private key.
- It checks the listed expiration date only. It does not determine Apple's live trust or revocation status.
- Do not import certificates, private keys, or passwords belonging to another person or organization.

## iOS limitations
- An ordinary iOS app cannot install arbitrary IPA files through public SwiftUI APIs.
- This app does not sign, install, or sideload IPA files, bypass Apple code signing, or jailbreak iOS.
- A certificate that has not expired is not necessarily trusted or unrevoked.

## Build
1. Use a Mac with a compatible version of Xcode.
2. Create a new iOS App project named `CART3R_JAILBREAK`, using SwiftUI.
3. Replace the generated app source with `CART3R_JAILBREAK/ContentView.swift`.
4. Set the deployment target to iOS 16 or later.
5. Select your own eligible Apple signing team in Xcode.
6. Build and test on a device you are authorized to use.

A Windows PC alone cannot compile an iOS app with Xcode. Account enrollment and signing should be handled by a parent/guardian where required.
