# Ubuntu lab VM in Oracle VirtualBox

Use this when you want a **Linux** environment separate from Windows (closer to NCAE-style practice). The trainer runs **inside the guest** terminal.

## 1. Install VirtualBox (Windows host)

Install [Oracle VirtualBox](https://www.virtualbox.org/) on Windows. Reboot if the installer asks you to.

## 2. Download Ubuntu ISO

Download **Ubuntu 22.04 LTS desktop** (or server) ISO from [ubuntu.com](https://ubuntu.com/download/desktop). Note where you saved the `.iso` file.

## 3. Create the VM

1. VirtualBox → **New**.
2. Name: e.g. `ncae-lab`, type **Linux**, version **Ubuntu (64-bit)**.
3. Memory: **4096 MB** or more if your host has RAM to spare.
4. Virtual disk: **VDI**, **Dynamically allocated**, **25 GB** or more.

## 4. Install Ubuntu in the VM

1. Select the VM → **Settings** → **Storage** → empty CD → choose the Ubuntu `.iso`.
2. **Start** the VM and follow the Ubuntu installer (create a user, set password).
3. After first login, open **Terminal** and update packages:

   ```bash
   sudo apt update && sudo apt upgrade -y
   ```

## 5. Guest Additions (shared clipboard, better display, shared folders)

In the running VM menu: **Devices → Insert Guest Additions CD image**.

Then in the VM terminal:

```bash
sudo apt install -y build-essential dkms linux-headers-$(uname -r)
sudo mkdir -p /mnt/cdrom
sudo mount /dev/cdrom /mnt/cdrom
cd /mnt/cdrom
sudo ./VBoxLinuxAdditions.run
sudo reboot
```

If your Ubuntu version offers **Guest Additions from apt** instead, you can use:

```bash
sudo apt install -y virtualbox-guest-utils virtualbox-guest-x11
sudo reboot
```

## 6. Put this project in the VM

Pick one:

- **Git:** push the repo to GitHub from Windows, then in the VM:

  ```bash
  sudo apt install -y git python3 python3-venv python3-pip
  cd ~
  git clone https://github.com/YOUR_USER/YOUR_REPO.git
  cd YOUR_REPO
  ```

- **Shared folder:** VirtualBox **Devices → Shared Folders** → add your Windows project folder → enable **Auto-mount**. After Guest Additions work, the share often appears under `/media/sf_<name>` (you may need to add your user to the `vboxsf` group: `sudo usermod -aG vboxsf $USER` then log out and back in).

## 7. Install and run the trainer (inside the VM)

```bash
cd ~/YOUR_REPO
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -U pip
pip install -e .
python -m ncae_trainer doctor
python -m ncae_trainer run tutorial-01
```

## 8. Snapshots (strongly recommended)

1. After the steps above succeed, **shut down** the VM cleanly (Ubuntu → Power Off / Shutdown, not “Power off the machine” from VirtualBox unless necessary).
2. In VirtualBox Manager, select the VM → **Snapshots** → **Take** → name it **`trainer-clean`**.
3. Before messy practice: **restore** `trainer-clean` when you want a known-good state.

Snapshots are stored on your Windows disk; leave enough free space.

## Troubleshooting

- **No scenarios:** run commands from the directory that contains `pyproject.toml` and the `scenarios/` folder (`pwd` should show that path).
- **`trainer` not found:** use `python -m ncae_trainer …` (same as on Windows).
- **Slow VM:** close other heavy apps on the host; give the VM more CPUs in **Settings → System → Processor** if you have cores to spare.
