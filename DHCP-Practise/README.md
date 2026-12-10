# DHCP Practice A

This project builds a DHCP server on Debian (`debian/bookworm`) with Vagrant and VirtualBox. The server gives IP addresses to two clients in an internal network. It also works as a router with NAT, so the clients can reach the public network.

## Machines

| Machine | Role | Network |
|---|---|---|
| dhcp | DHCP server and router | `eth1` in the public network (`enp3s0`), `eth2` in the internal network `intnet` with the IP `192.168.57.10` |
| c1 | DHCP client | internal network `intnet`, gets an IP from the dynamic range |
| printer | DHCP client with a fixed IP | internal network `intnet` (MAC `9c:6b:00:0b:ef:bc`), configured to get `192.168.57.111` |

## Requirements

- VirtualBox
- Vagrant
- Git

## How to start

1. Clone this repository and enter the folder.
2. Open the file `Vagrantfile` and write the name of your network adapter in the `bridge` option of `dhcp` (currently `enp3s0`).
3. Open the file `server.sh` and write the gateway of your public network in the last line (currently `192.168.5.2`).
4. Run this command to create the three machines:

```bash
vagrant up
```

5. Enter a machine with this command. Use `dhcp`, `c1` or `printer`:

```bash
vagrant ssh dhcp
```

The values in this repository come from my local environment (`enp3s0` as the bridged interface and `192.168.5.2` as the default gateway). You must adapt them for your own network.

## What each file does

| File | What it does |
|---|---|
| `Vagrantfile` | Defines the three Debian Bookworm machines (`dhcp`, `c1`, `printer`), their networks and MAC addresses |
| `server.sh` | Installs `isc-dhcp-server`, sets `INTERFACESv4="eth2"`, copies `dhcpd.conf`, enables IP forwarding and NAT (`MASQUERADE` on `eth1`), and sets the default route |
| `client.sh` | Replaces the default gateway (`10.0.2.2`) with the DHCP server (`192.168.57.10`) in the clients |
| `dhcpd.conf` | Configuration of the ISC DHCP server |
| `doc` | The tests with every command and its output |

## DHCP configuration

- The default lease time is one day (`86400` seconds) and the maximum is eight days (`691200` seconds).
- The domain name is `msanfer1403.test`.
- The name servers are `10.0.0.2` and `4.4.4.4`.
- The subnet is `192.168.57.0/24`.
- The dynamic range goes from `192.168.57.20` to `192.168.57.50`.
- The router given to the clients is `192.168.57.10`.
- The `host printer` block assigns the fixed IP `192.168.57.111` with a lease time of 2 hours (`7200` seconds) to MAC `08:00:27:5c:f4:37`. *(Note: Make sure the MAC address in `dhcpd.conf` matches the one defined in `Vagrantfile`, `9c:6b:00:0b:ef:bc`, so the fixed reservation applies properly).*

## Tests

Every file in the `doc` folder shows the commands I ran and their output as text.

| File | What it checks |
|---|---|
| `doc/01-server-setup.md` | Network interfaces of the server and DHCP installation |
| `doc/02-dhcp-service.md` | Syntax, service status and open UDP port |
| `doc/03-client-c1.md` | Dynamic IP of `c1`, log messages and leases |
| `doc/04-printer-fixed-ip.md` | Fixed IP of `printer`, release and renew |
| `doc/05-routing-nat.md` | IP forwarding, NAT and ping from the clients |

## Useful commands

On the server (`dhcp`):

```bash
sudo dhcpd -t
sudo systemctl status isc-dhcp-server.service
sudo ss -lun
sudo cat /var/log/syslog | grep dhcpd
sudo cat /var/lib/dhcp/dhcpd.leases
```

On a client (`c1` or `printer`):

```bash
ip a
sudo ifdown eth1
sudo ifup eth1
sudo dhclient -v eth1
```

## Notes

- The script `server.sh` installs and configures everything at once (`eth2` for DHCP, `eth1` for NAT). For this reason the service restarts with the custom `dhcpd.conf` right away.
- Notice the MAC mismatch between `Vagrantfile` (`9c:6b:00:0b:ef:bc`) and `dhcpd.conf` (`08:00:27:5c:f4:37`); updating `dhcpd.conf` to `9c:6b:00:0b:ef:bc` ensures `printer` always gets `192.168.57.111`.
- After `ifdown` and `ifup` the client can lose its default route if `10.0.2.2` takes over again. It can be added back with `ip r add default via 192.168.57.10`.

## Resumen en español

Este proyecto crea un servidor DHCP en Debian (`debian/bookworm`) con Vagrant y VirtualBox. El servidor asigna direcciones IP a dos clientes en una red interna (`intnet`) y actúa como router con NAT para darles salida a la red pública.

Hay tres máquinas definidas en el `Vagrantfile`:
- **`dhcp`**: es el servidor DHCP y router, con la IP `192.168.57.10` en la red interna (`eth2`) y salida puenteada en `enp3s0` (`eth1`).
- **`c1`**: cliente DHCP que recibe una IP del rango dinámico (`192.168.57.20` - `192.168.57.50`).
- **`printer`**: cliente DHCP con MAC `9c:6b:00:0b:ef:bc` configurado para recibir la IP fija `192.168.57.111` bajo el dominio `msanfer1403.test`.

Para empezar hay que clonar el repositorio, adaptar en el `Vagrantfile` el nombre de tu adaptador de red (`enp3s0`) y en `server.sh` la puerta de enlace de tu red (`192.168.5.2`), y ejecutar `vagrant up`.