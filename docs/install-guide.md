# Install Names of Jesus on your iPhone (SideStore)

The same free path as Kinbir. You need SideStore already set up on your iPhone.

## Step 1: Download NamesOfJesus.ipa from GitHub

1. Open the `names-of-jesus` repo on GitHub and tap the **Actions** tab.
2. Tap the newest run of **CI** that has a **green tick**.
   - Yellow dot means it is still building. Wait and refresh.
   - Red X means it failed. Screenshot it and send it to Claude.
3. Scroll to the bottom to **Artifacts**. Tap **NamesOfJesus-build-NUMBER** to download it.
4. It downloads as a `.zip` into **Files**, then **Downloads**. Tap it once to unzip. Inside is **NamesOfJesus.ipa**.

## Step 2: Install with SideStore

1. Open **LocalDevVPN** and tap **Connect**.
2. Open **SideStore** and go to **My Apps**.
3. Tap the **+** in the top left and choose **NamesOfJesus.ipa** from Files.
4. Wait until the app appears in the list. This takes about a minute.

## Good to know

- A free Apple ID can have **3 sideloaded apps** active at once. Remove one first if SideStore says you are at the limit.
- Sideloaded apps **stop opening after 7 days** unless you refresh them in SideStore.
- Until real recordings are added, the voices are placeholders: robot speech that only shows which name is which.
- The full version cannot be bought in a sideloaded build. The purchase works once the product exists in App Store Connect.

## Later: TestFlight

When you have the paid Apple Developer account, add the same 8 secrets Kinbir uses to the
`names-of-jesus` repo (Settings, Secrets and variables, Actions): `ASC_KEY_ID`, `ASC_ISSUER_ID`,
`ASC_KEY_P8_BASE64`, `APPLE_TEAM_ID`, `MATCH_GIT_URL`, `MATCH_PASSWORD`,
`MATCH_GIT_BASIC_AUTHORIZATION` and `BUNDLE_ID` (set to the app's bundle identifier). Create the app
in App Store Connect with that bundle identifier, and the full version as a non-consumable product
with the identifier in `Core/AppConfig.swift`. Then run the **TestFlight** workflow from the Actions
tab. This workflow is adapted from Kinbir's and has not been run for this app yet.
