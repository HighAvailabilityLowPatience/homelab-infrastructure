# Windows Server baseline

[baseline.ps1](baseline.ps1) prepares Windows Server 2019 and newer, including the lab's Server 2022 VM, for Server Manager remote management and SSH. Run from **Windows PowerShell 5.1 as Administrator**.

Check only:

```powershell
.\baseline.ps1
```

Install/configure the baseline:

```powershell
.\baseline.ps1 -Apply -ManagementSubnet 192.168.1.0/24
```

Apply installs the Windows OpenSSH Server capability if missing, enables/starts `sshd` and WinRM with Automatic startup, enables Server Manager remote management with Microsoft's `Configure-SMRemoting.exe`, and creates named TCP22/5985 firewall rules for the management subnet on Domain/Private profiles. Capability installation needs an available Windows servicing source and may request a reboot; the script never reboots automatically.

Server Manager itself is a GUI, **not a service that runs at boot**. The baseline keeps its remote-management services available at boot. Open the console after sign-in on Desktop Experience or use Server Manager on another management computer for a Server Core installation. This script does not install a desktop or force the GUI open at login.

Checks cover installed OpenSSH, valid SSH configuration, service state/startup, local listeners and a local WinRM response. It prints Server Manager's remote-management status for operator review, network profiles and remaining remote checks. Exit0 means these local checks passed; exit1 means failed checks or reboot required; exit2 means setup/apply error. The script has not been executed on Windows or PowerShell-parser validated in this authoring environment.

Existing SSH settings, keys, accounts, passwords, IPs, DNS, domain membership and server roles remain unchanged. Keys/ACLs still need separate setup if missing; administrator SSH keys commonly use `%ProgramData%\ssh\administrators_authorized_keys`. No TrustedHosts wildcard, Basic authentication, UAC token-filter change, HTTPS listener or legacy DCOM firewall expansion is applied. Workgroup/domain credentials and management-client trust may need deliberate configuration.

The two named firewall rules do **not** override broader built-in or Group Policy rules. OpenSSH installation and Server Manager configuration can enable their standard firewall rules; review effective access before deployment. Repeated apply updates baseline rule state/scope; local or GPO blocking rules may still prevent connectivity. Existing custom ports or HTTPS-only WinRM need review rather than treating this default-port baseline as universal.

Before calling the server ready, open a new SSH session from the management computer, add/refresh the server in Server Manager, verify effective firewall access and recheck after an agreed reboot. No logging agent, exporter, application role or recovery procedure is included in this Windows baseline.

Microsoft references: [Server Manager remote management](https://learn.microsoft.com/en-us/windows-server/administration/server-manager/configure-remote-management-in-server-manager), [OpenSSH installation](https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_install_firstuse), [Windows SSH keys](https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_keymanagement).
