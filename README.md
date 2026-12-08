# neckrez-cli

[![tests](https://github.com/Sauberr/neckrez-cli/actions/workflows/test.yml/badge.svg)](https://github.com/Sauberr/neckrez-cli/actions/workflows/test.yml)
[![docker](https://github.com/Sauberr/neckrez-cli/actions/workflows/docker.yml/badge.svg)](https://github.com/Sauberr/neckrez-cli/pkgs/container/neckrez)

Command-line client for [Neckrez](https://neckrez.tech): rent a VPS, dedicated CPU, NVIDIA GPU or bare metal server, pay with crypto, and manage it from your terminal.

- One file, Python 3.8+, standard library only. Install with `pip`, or download the single file.
- Works with the public [Neckrez REST API](https://neckrez.tech/docs/api).
- Servers run on Neckrez Cloud, Vultr, DigitalOcean, Linode and Hetzner, billed by the hour from one prepaid balance.

## Install

```bash
pip install neckrez-cli      # or: pipx install neckrez-cli
neckrez --version
```

Or download the single file:

```bash
curl -fsSL https://neckrez.tech/cli/neckrez -o /usr/local/bin/neckrez
chmod +x /usr/local/bin/neckrez
neckrez --version
```

Or clone this repository and run `./neckrez`.

Or run it in Docker (linux/amd64 and linux/arm64, no Python needed):

```bash
docker run --rm ghcr.io/sauberr/neckrez plans
docker run --rm -e NECKREZ_API_KEY ghcr.io/sauberr/neckrez ls
```

To keep a saved login between runs, mount a volume: `docker run --rm -it -v neckrez:/home/neckrez/.config/neckrez ghcr.io/sauberr/neckrez login`. The image is also on Docker Hub as `sauberr/neckrez`. Tags: `latest`, `0.2` and `0.2.0`.

## Log in

Create an API key in the dashboard at [neckrez.tech/dashboard/api-keys](https://neckrez.tech/dashboard/api-keys), then:

```bash
neckrez login            # asks for the key, input is hidden
```

The key is saved to `~/.config/neckrez/config.json` (readable only by you). `NECKREZ_API_KEY` and `NECKREZ_API_URL` override the saved config, which is handy in CI.

## Quick start

```bash
neckrez plans --type vps                 # live prices, no key needed
neckrez locations                        # live locations, no key needed
neckrez deploy web-1 --plan ion --location AMS --ssh-key --wait
neckrez ls
neckrez ssh web-1
neckrez rm web-1                         # billing stops
```

Top up without opening the dashboard:

```bash
neckrez topup --coins                    # coin ids, e.g. usdtbsc, btc
neckrez topup 20 --currency usdtbsc      # address + exact amount to send
neckrez topup --status <deposit-id>      # credited once the network confirms
```

## Commands

| Command | What it does |
|---|---|
| `login` / `logout` | Save or forget the API key |
| `balance` | Prepaid balance and recent transactions |
| `topup AMOUNT --currency ID` | Top up with crypto: prints the address and the exact amount; `--coins` lists coins, `--status ID` checks a payment |
| `deposits` | Your recent top-ups |
| `plans [--type vps\|dedicated\|gpu\|metal] [--provider P] [--max-price N] [--available]` | Plans with live prices |
| `locations [--provider P]` | Locations |
| `os [NAME] [--provider P]` | Operating systems and versions |
| `deploy NAME --plan ID --location CODE [options]` | Create a server, or up to 10 with `--count` |
| `ls` | Your servers |
| `show SERVER` | Full details of one server |
| `start` / `stop` / `reboot` / `swap-ip SERVER [--wait]` | Power actions and a new public IPv4 |
| `reset-password SERVER [--password P] [--port N]` | New root password without a reinstall (the server's recovery key) |
| `rm SERVER [-y]` | Delete a server |
| `ssh SERVER [-- ssh args]` | Open an SSH session |
| `backups ls\|create\|restore\|rm` | Snapshots kept for 7 days |

`SERVER` is an id, an id prefix or an exact name. Add `--json` to any command for machine-readable output.

Useful `deploy` options: `--provider vultr|digitalocean|linode|hetzner|ncloud`, `--os ubuntu --os-version 24.04`, `--app docker`, `--ssh-key [FILE]`, `--cloud-init FILE`, `--count N`, `--wait`.

## Examples

Deploy three servers for a test and remove them afterwards:

```bash
neckrez deploy worker --count 3 --plan quark --location FRA --ssh-key --wait --json
neckrez ls --json | jq -r '.[] | select(.name | startswith("worker-")) | .id' | xargs -n1 neckrez rm -y
```

Find the cheapest GPU you can order right now:

```bash
neckrez plans --type gpu --available
```

## About Neckrez

[Neckrez](https://neckrez.tech) is a crypto-paid cloud host. Sign-up needs only an email, payment is in Bitcoin, USDT, Monero and 300+ other coins, and servers are billed by the hour with a monthly cap. It is a reseller: the machines run on Vultr, DigitalOcean, Linode and Hetzner.

- Website: https://neckrez.tech
- API docs: https://neckrez.tech/docs/api
- Terms: https://neckrez.tech/legal/terms
- Support: support@neckrez.tech

## Development

The tests run offline, with no API key and no network:

```bash
python -m unittest discover -s tests -v
```

Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## License

MIT, see [LICENSE](LICENSE).
