# MikroTik CHR in VirtualBox

Use this for VM **`ncae-router`**. Linux service VMs use internal network **`intnet-ncae`** and gateway **`192.168.88.1`**.

## 1. Download CHR

From [MikroTik download](https://mikrotik.com/download), get **Cloud Hosted Router** for your hypervisor (OVA or VDI for VirtualBox).

## 2. Import VM

1. VirtualBox → **File → Import appliance** (if OVA) or create a Linux VM and attach the CHR disk.
2. Name: **`ncae-router`**
3. **Adapter 1:** NAT (optional internet for updates)
4. **Adapter 2:** Internal network **`intnet-ncae`** (lab LAN)

## 3. First login

Default user **`admin`** with **no password** (set one immediately).

Use **WinBox** from Windows (connect to the VM IP on the internal network after you assign it) or serial console.

## 4. Apply lab addressing

Copy/adapt [`../NCAE/mikrotik-router/network-plan.rsc`](../NCAE/mikrotik-router/network-plan.rsc) in the RouterOS terminal, or set manually:

- LAN: `192.168.88.1/24` on the internal NIC
- DHCP pool optional (or use static IPs on each Linux VM per service README)

## 5. Linux guests

On each Ubuntu/Rocky VM, second NIC → **`intnet-ncae`**, static IP per [`lab-topology.md`](lab-topology.md), gateway **`192.168.88.1`**.

## 6. Snapshot

After baseline config: snapshot **`router-clean`**.

## Licensing

CHR includes a free tier with throughput limits; see MikroTik’s CHR page for current limits.
