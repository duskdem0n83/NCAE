# MikroTik router VM (CHR)

**VM name:** `ncae-router`  
**OS:** MikroTik RouterOS (CHR image)  
**Example LAN IP:** `192.168.88.1/24` on `ether2`

RouterOS is **not** stored in git (license/vendor). This folder has the **lab plan** and checklist.

## Clone on your Windows host (for notes)

```bash
git clone https://github.com/duskdemon83/NCAE.git
cd NCAE/mikrotik-router
```

Configure the router in **WinBox** or **SSH** after importing CHR into VirtualBox.

## Setup

Full steps: [`../../docs/virtualbox-mikrotik.md`](../../docs/virtualbox-mikrotik.md)

1. Download **CHR** from [mikrotik.com/download](https://mikrotik.com/download)
2. Import into VirtualBox; NIC1 **NAT** (optional WAN), NIC2 **Internal network** `intnet-ncae`
3. Apply `network-plan.rsc` (edit passwords first) or configure manually
4. Snapshot: **`router-clean`**

## Other VMs

Point default gateway to **`192.168.88.1`** on the internal LAN.
