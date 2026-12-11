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

This needs the paid Apple Developer account. Add these 7 secrets to the `names-of-jesus` repo
(Settings, Secrets and variables, Actions):

| Secret | What it is |
|--------|------------|
| `APPLE_TEAM_ID` | Your Team ID, from the Membership page of developer.apple.com |
| `ASC_KEY_ID` | The Key ID of an App Store Connect API key (Users and Access, Integrations) with the App Manager role |
| `ASC_ISSUER_ID` | The Issuer ID shown above the list of keys |
| `ASC_KEY_P8` | The whole text of the `.p8` file you download for that key (it can be downloaded once only) |
| `MATCH_GIT_URL` | The https address of an empty private GitHub repo that will hold the signing certificates |
| `MATCH_PASSWORD` | A password you invent. It locks the certificates. Keep a copy. |
| `MATCH_GIT_TOKEN` | A GitHub token that can read and write that certificates repo |

Create the app in App Store Connect with the bundle identifier in `Core/AppConfig.swift`, and the
full version as a non-consumable product with the product identifier in the same file. Then run the
**TestFlight** workflow from the Actions tab. This workflow has not been run for this app yet.
