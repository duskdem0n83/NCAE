# Rocky Linux lab VM in Oracle VirtualBox

Use this VM for **non-web** competition-style services (DNS, mail, databases, internal daemons, firewall rules on Rocky, etc.). The **web server** should be a separate **Ubuntu** guest — see **`docs/virtualbox-ubuntu.md`** and **`docs/lab-topology.md`**.

## 1. Install VirtualBox (Windows host)

Install [Oracle VirtualBox](https://www.virtualbox.org/) on Windows.

## 2. Download Rocky Linux ISO

Download **Rocky Linux 9** (or **8**) minimal or DVD ISO from [rockylinux.org](https://rockylinux.org/download). Note the `.iso` path.

## 3. Create the VM

1. VirtualBox → **New**.
2. Name: e.g. `ncae-services`, type **Linux**, version **Red Hat (64-bit)**.
3. Memory: **4096 MB** or more.
4. Disk: **VDI**, dynamic, **25 GB** or more.

## 4. Install Rocky in the VM

1. **Settings → Storage** → attach the Rocky `.iso`.
2. **Start** the VM and complete the installer (user, password, enable network).
3. After login, update packages:

   ```bash
   sudo dnf -y update
   sudo dnf -y install epel-release
   ```

## 5. Guest Additions

Same flow as other Linux guests: **Devices → Insert Guest Additions CD image**, then (example for Rocky 9):

```bash
sudo dnf install -y gcc kernel-devel kernel-headers make perl
sudo mkdir -p /mnt/cdrom
sudo mount /dev/cdrom /mnt/cdrom
cd /mnt/cdrom
sudo ./VBoxLinuxAdditions.run
sudo reboot
```

## 6. Put this project in the VM

**Git** (after pushing from Windows):

```bash
sudo dnf install -y git python3 python3-pip
cd ~
git clone https://github.com/YOUR_USER/YOUR_REPO.git
cd YOUR_REPO
```

Or use a **shared folder** from VirtualBox (Guest Additions required); add your user to `vboxsf` if needed: `sudo usermod -aG vboxsf $USER`.

## 7. Install and run the trainer

Rocky 9 often ships Python 3.9+; use **3.11+** if available (`python3.11`) or install from AppStream/modules as your site allows:

```bash
cd ~/YOUR_REPO
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -U pip
pip install -e .
python -m ncae_trainer doctor
python -m ncae_trainer run tutorial-01
```

## 8. Snapshots

After `doctor` and `run tutorial-01` succeed, shut down cleanly and take snapshot **`trainer-clean`**. Restore it before each practice session.

## Rocky vs Ubuntu (quick reference)

| Task | Rocky | Ubuntu (web VM) |
|------|--------|------------------|
| Packages | `dnf install` | `apt install` |
| Services | `systemctl` | `systemctl` |
| Firewall (typical) | `firewalld` | `ufw` / `nftables` |
| SELinux | often **enforcing** | usually off by default |

Practice **SELinux contexts and booleans** on Rocky when scenarios target “everything else.”
