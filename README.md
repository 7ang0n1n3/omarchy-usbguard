# USBGuard for Omarchy

Current version: 1.1.3. See the [release notes](CHANGELOG.md).
The project uses the [MIT License](LICENSE).

USBGuard for Omarchy is a Quickshell utility that shows USB devices and manages USBGuard policy.
A policy is a set of device access rules.
The app uses the installed Omarchy shell modules, `qs.Commons` and `qs.Ui`, for its appearance and controls.
These modules supply colors, fonts, spacing, control states, borders, corner radius, and Nerd Font symbols.
Hyprland controls window shadows and opacity.

## Requirements and installation

Development used Quickshell 0.3.1, USBGuard 1.1.4, and the Lua-based Omarchy shell at `/usr/share/omarchy/shell` on this machine.
The helper is a separate program with administrator permissions.
It requires Python 3 and pkexec.
The app also requires Bash and coreutils (`timeout`, `stdbuf`), which Omarchy already includes.
Only the tests require Node.js.

### Install the shell plugin from Git

The first command copies the source from Git without running the helper installer.
Before you run the second command, review the helper.
If your account has USBGuard read access, the app can read device information without the helper.

```bash
omarchy plugin add https://github.com/7ang0n1n3/omarchy-usbguard.git
bash ~/.config/omarchy/plugins/tangonine.usbguard/install-privileged.sh
omarchy plugin enable tangonine.usbguard
omarchy restart shell
omarchy-shell shell toggle tangonine.usbguard
```

Enabling the plugin updates the Omarchy shell configuration.
Restarting the shell loads nested QML types from the new source copy.
QML types define interface components.
IPC lets separate programs communicate.
Tests showed that reloading without a restart can delay panel registration for IPC.

To update or remove this Git installation, use the commands below.

```bash
omarchy plugin update tangonine.usbguard
omarchy restart shell
# If the helper changed, review and reinstall it:
bash ~/.config/omarchy/plugins/tangonine.usbguard/install-privileged.sh
# Removal:
omarchy plugin remove tangonine.usbguard
```

The root account owns the helper and polkit policy.
Polkit controls requests for administrator permissions.
These files remain until you remove them with the command in “Permissions and policy.”
Removal keeps the USBGuard rules, package, and existing IPC access control lists (ACLs).
An ACL defines which operations an account can perform.

### Optional standalone installation

Standalone mode runs the app separately from the Omarchy shell.
A source checkout is a local copy of the repository.
Use a separate source checkout for the standalone launcher and the installer that keeps plugin versions.
Do not install over a Git-managed plugin with the same ID.
The installer refuses destinations that it does not own.

Before installation, review the exact commit in your local source checkout.
Run these commands from that checkout:

```bash
bash install-privileged.sh
bash install.sh
quickshell -c usbguard --no-duplicate
```

The installer creates a standalone copy in `~/.config/quickshell/usbguard` and a versioned plugin copy in `~/.config/omarchy/plugins/tangonine.usbguard`.
It also creates the launcher at `~/.local/share/applications/omarchy-usbguard.desktop`.
The standalone copy contains module links in its installed directory.
The Git source and installed plugin contain no symbolic links, which point to other files.
Old installed versions, identified by their content, remain until you uninstall the app.

```bash
# After reviewing an updated exact source commit:
bash install.sh
# Close standalone mode before updating or removing it.
bash uninstall.sh
```

Use either plugin or standalone mode for normal operation.
Standalone mode reads the installed Omarchy theme modules and reloads active theme files every 2.5 seconds.
The daemon is the USBGuard background service.
The user installer does not edit the daemon configuration, USB rules, permissions, or Hyprland configuration.

After a Git installation or update, restart the shell.
The shell can retain imported QML types.
The custom installer uses new content URLs for each version.

### Installation error after moving a checkout

The standalone installer records the absolute source checkout path in `.usbguard-source` inside both installed copies.
Moving or cloning the source to another directory does not update these marker files.
The next `./install.sh` command can fail with `Existing plugin has no matching ownership marker` or `Destination belongs to another installation`.

Before you change anything, read the existing plugin marker:

```bash
cat "${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins/tangonine.usbguard/.usbguard-source"
```

If the marker points to your previous USBGuard checkout, use these recovery steps:

1. Close the standalone app.
2. Back up the existing plugin directory outside the Omarchy plugin directory.
3. If the standalone directory exists, back it up outside the Omarchy plugin directory.
4. Make sure that both copies belong to your standalone installer.
5. Update each `.usbguard-source` file to the absolute path of the new checkout.
6. Run `./install.sh` from that checkout.
7. Keep the backups until the updated plugin and launcher work.
8. Use this checkout for future updates and `uninstall.sh`.

The installation paths appear above.
Installations that use `XDG_CONFIG_HOME` use that directory instead of `~/.config`.

If a marker is missing or Git manages the plugin, investigate the installation separately.
Do not add an ownership marker to bypass an installation conflict.
For Git installations, use `omarchy plugin update` and `omarchy plugin remove` as described above.
This recovery does not require changes to USBGuard policy or reinstallation of the helper.

## Permissions and policy

Every device or rule change runs `pkexec --disable-internal-agent /usr/local/libexec/omarchy-usbguard-action`.
After any safety confirmation in the app, the Omarchy polkit agent asks for administrator authentication.
The interface never runs as root and never handles passwords.
Opening, searching, and refreshing do not trigger authentication.

From the source checkout, install the helper and policy files once:

```bash
bash install-privileged.sh
```

The installer requires administrator authentication.
It creates a helper owned by root, with permissions 0755, and `/usr/share/polkit-1/actions/org.omarchy.usbguard.policy`, with permissions 0644.
The helper does not use setuid, which grants the file owner's permissions on execution.
The policy applies only to that helper path and uses `auth_admin`, not `auth_admin_keep`.
Polkit denies requests from inactive and remote sessions.
Existing polkit rules defined by administrators remain authoritative.

The installer adds no USBGuard group, write ACL, or sudo rule.
It does not restart the daemon.
The helper uses Python 3 in isolated mode (`-I`) for the code that needs administrator permissions.
The app remains QML/Quickshell.

The helper accepts six fixed actions, a numeric ID, and the selected record.
After authentication, it reads the record again and rejects targets that changed or disconnected.
It runs only `/usr/bin/usbguard`, with fixed argument arrays and a clean environment.
An argument array passes each command input separately.
The helper cannot run arbitrary commands or accept policy or configuration paths.

CLI means command-line interface.
CLI calls stop after ten seconds.
The interface allows three minutes for authentication.
If you cancel authentication or polkit denies it, the app does not retry or make a change.

The existing read access for this ordinary user account is sufficient.
For another account, an administrator can grant the optional browsing permissions below.
Before you grant access, review the existing ACLs.

```bash
sudo usbguard add-user "$USER" --devices=list,listen --policy=list --parameters=list
```

Do not replace an existing ACL without reviewing it.
These permissions allow reads and events, but they do not allow device or policy changes.
The configured `IPCAccessControlFiles` directory must be active.
The app does not change it.
This setup does not require a USBGuard group membership.

To test authentication without changing a device, run this command after you install the helper:

```bash
pkexec --disable-internal-agent /usr/local/libexec/omarchy-usbguard-action check
```

Removing the app files for your user account keeps the support files owned by root.
After you uninstall the app, run this command to remove those support files:

```bash
sudo rm /usr/local/libexec/omarchy-usbguard-action /usr/share/polkit-1/actions/org.omarchy.usbguard.policy
```

The package was available in the Arch `extra` repository when inspected.
To install it on Arch, run:

```bash
sudo pacman -S usbguard
```

Before you first start the service, review and configure a policy.
Pay particular attention to keyboards, mice, and hubs.
The installer does not generate or replace a policy.
If the app reports an inactive daemon, inspect `systemctl status usbguard.service`.

### Inspected machine configuration

Inspection of `/etc/usbguard/usbguard-daemon.conf` and `/etc/usbguard/rules.conf` did not change either file.
The daemon uses the following configuration.
New connections start blocked on this machine.

```ini
RuleFile=/etc/usbguard/rules.conf
RuleFolder=/etc/usbguard/rules.d/
ImplicitPolicyTarget=block
InsertedDevicePolicy=block
PresentDevicePolicy=apply-policy
DeviceRulesWithPort=false
IPCAccessControlFiles=/etc/usbguard/IPCAccessControl.d/
```

“Always allow” saves a rule and allows the current connection, but it does not override `InsertedDevicePolicy=block`.
An administrator must decide separately whether to change the insertion policy.
The app does not change it.
When `get-parameter InsertedDevicePolicy` is permitted, the app shows this condition in its footer.

## Using the app

The app has three views:

- Devices shows live devices that USBGuard recognizes. The app adds manufacturer and product details from sysfs when available. Sysfs exposes device information from the Linux kernel. Device status always comes from USBGuard.
- Rules shows the daemon policy, including rules for disconnected devices. The app keeps broad and wildcard rules and identifies them by rule ID. This view is not a history of every device.
- Activity shows successful actions and errors from the current app session. It is not the daemon audit log.

Click a device to open its details.
Click the ellipsis to open its actions.
Search covers product, manufacturer, vendor/product ID, serial, USBGuard ID, and hash.
A hash is a value calculated from device information.
Status badges always include text.

Device details list rules with an identical hash.
An identical hash shows an association, but it does not prove that a complex rule matches.
To inspect all conditions, expand the full record.

| Action | CLI used |
| --- | --- |
| Allow temporarily | `usbguard allow-device ID` |
| Block temporarily | `usbguard block-device ID` |
| Reject | `usbguard reject-device ID` |
| Always allow | `usbguard allow-device --permanent ID` |
| Always block | `usbguard block-device --permanent ID` |
| Delete saved rule | `usbguard remove-rule RULE_ID` |

The installed CLI help supports these commands and flags.
The daemon makes permanent changes through its supported methods, which can append or update a rule for a specific device.
The app never writes the policy file itself.
Removing a rule does not immediately change access for an already connected device.
Reject removes the device from the system.
The device can disappear from the live list until you physically reconnect it.

All block and reject operations require confirmation.
All permanent changes also require confirmation.
HID means human interface device.
Keyboard, mouse, composite HID, generic HID/security-key, and hub/controller functions receive an additional warning about losing access.
Cancel receives initial focus.
The app estimates device functions from USB interface metadata, which the device supplies.

Before a change, both the app and the authenticated helper read the relevant list again and compare the entire selected record.
This comparison protects against IDs that changed or were reused.
The CLI cannot combine the comparison and change into one indivisible operation.
A very small chance remains that the record changes between these steps.

The app refreshes when you open it, after actions, on request, and after `usbguard watch` events.
It groups events that arrive close together before refreshing.
A refresh every 30 seconds recovers from daemon restarts, missing event permissions, or policy edits from another client.
Commands stop after 10 seconds.
If a command times out, review the refreshed state before you retry.
The change can reach the daemon before the timeout, and the app never retries operations automatically.

### Keys

These shortcuts apply only to this window.
They do not interrupt text entry in search.
After you navigate the list, `Enter` opens details.

| Key | Action |
| --- | --- |
| `R` | Refresh |
| `/` | Focus search |
| `J/K` or arrows | Move the selection |
| `Enter` after list navigation | Open details |
| `Menu` | Open actions |
| `Tab` | Move between controls |
| `Enter`/`Space` | Activate the focused control |
| `Esc` | Dismiss a sheet, clear or leave search, or close the window |

### Optional Hyprland integration

This installation uses Lua.
The following additions are optional.
Before you assign Super+U, make sure that no existing binding uses it.

```lua
o.bind("SUPER + U", "USBGuard", "omarchy-shell shell toggle tangonine.usbguard")

-- Optional compact floating utility window (otherwise Hyprland may tile it):
o.window({ class = "^org[.]quickshell$", title = "^USBGuard$" }, {
  float = true,
  center = true,
  size = { 770, 680 },
})
```

For standalone mode, substitute `quickshell -c usbguard --no-duplicate` as the command.
After you edit the Lua configuration, run `hyprctl reload`.
Then run `hyprctl configerrors`.
The example follows the installed Omarchy helper and [Hyprland window rules](https://wiki.hypr.land/Configuring/Basics/Window-Rules/).

## Architecture and files

The following tree shows the application files and their roles.
USBGuard commands use argument arrays.
The app never builds shell command strings from device data.

```text
omarchy-usbguard/
├── shell.qml                 Standalone entry and IPC
├── Panel.qml                 Omarchy plugin entry, window and navigation
├── manifest.json             Omarchy panel plugin registration
├── components/
│   ├── Label.qml
│   ├── DeviceRow.qml
│   ├── StatusBadge.qml
│   ├── EmptyState.qml
│   ├── Sheet.qml
│   ├── ActionMenu.qml
│   ├── DeviceDetails.qml
│   └── ConfirmDialog.qml
├── services/
│   ├── UsbGuardService.qml    State, refresh, events and action preflight
│   ├── Command.qml            Bounded argv-based Process runner
│   ├── UsbGuardParser.js      Parsing, search, safety classification and argv
│   ├── usb-metadata.sh        Read-only sysfs metadata
│   └── Theme.qml              Standalone bridge to Omarchy theme loaders
├── tests/
│   ├── package_test.py
│   ├── helper_test.py
│   ├── parser.test.cjs
│   ├── fake-cli.cjs
│   ├── ServiceTest.qml
│   ├── run-service.sh
│   ├── VisualTest.qml
│   └── preview.sh
├── privileged/               Root-owned action helper and polkit policy
├── install-privileged.sh      One-time authenticated support installation
├── package-plugin.py          Atomic manifest switch to versioned QML releases
├── install.sh
├── uninstall.sh
├── VALIDATION.md
└── README.md
```

The shell helper runs without administrator permissions and reads sysfs.
The separately installed helper makes sure that each requested change is valid and performs it after authentication.
The app always shows text from devices as plain text.
It uses no C++, Python GUI, Electron, GTK, web runtime, additional icon set, or separate theme.

## Tests and troubleshooting

With Node.js, Python 3, and Bash installed, run the portable test suite with `./tests/run`.
[RELEASE-PREFLIGHT.md](RELEASE-PREFLIGHT.md) records release readiness and remaining requirements.
The individual test and preview commands follow.

```bash
node tests/parser.test.cjs
python3 tests/helper_test.py
python3 tests/package_test.py
bash tests/run-service.sh
bash tests/preview.sh
```

The marketplace preview at the repository root uses only fictional USB records committed to Git.
In an Omarchy Wayland session, reproduce it with `./demo/run`.
The demo uses an empty temporary workspace and restores the previous workspace on exit.

Service tests use real Quickshell Process integration with a fake CLI in a private `/tmp` directory.
They do not access the real daemon.
The preview also uses fake devices and a private HOME for theme tests.
The tests print logs and command traces when they finish.
See [VALIDATION.md](VALIDATION.md) for test results and limits.

Version 1.1.2 fixes a QML name collision that prevented system theme colors from loading.
Omarchy types use explicit `Commons.Color` references so that the Qt `Color` type cannot hide the shared theme object.
For plugin mode, update the plugin to load the fix.
Then restart the shell.
For standalone mode, rerun the standalone installer.
Then reopen the app.

The visual preview exposes its current colors for comparison with the active theme.
In the command below, use the preview directory that `tests/preview.sh` prints.

```bash
quickshell ipc -p /tmp/usbguard-preview.XXXXXX/app call preview theme
```

To inspect runtime logs, devices, rules, and service status, run:

```bash
quickshell log -c usbguard -t 80
usbguard list-devices
usbguard list-rules
systemctl status usbguard.service
```

The information button shows setup instructions, the version, and the service state.
It also shows separate IPC status for devices and policy, plus expandable diagnostic output.
Failed list calls clear old data so that disconnected devices do not appear current.
The app reports unknown or unsupported output instead of showing an empty list without explanation.

If `qs.Commons`/`qs.Ui` cannot load, make sure that the installed Omarchy shell path is correct.
If needed, rerun the standalone installer.
The app depends on these Omarchy interface modules.
Changes to these modules can require app updates.

The host portal provides access to desktop services.
A host-portal registration warning can occur because standalone Quickshell shares the `org.quickshell` application ID with the shell.
This warning did not affect USBGuard operation during tests.

Before you uninstall a copy managed by the standalone installer, close the app.
From its source checkout, run `bash uninstall.sh`.
The script disables and removes its owned plugin copy, matching standalone link, and desktop launcher.
It keeps the source, USBGuard rules, package, and IPC ACLs.
Remove any optional key binding or window rule that you added separately.

References include the installed USBGuard CLI help, manual pages, and [upstream USBGuard documentation](https://github.com/USBGuard/usbguard).

For plugin action failures, inspect the loaded backend and release path with this command.
The backend is the component that performs device actions.
The expected backend is `polkit-v3`.

```bash
omarchy-shell shell call tangonine.usbguard diagnosticsSnapshot ''
```

Diagnostics distinguish failures during listing, preparation for a change, and authenticated actions.
After you reinstall the plugin, run `omarchy-shell shell rescanPlugins`.
Then reopen the panel.
