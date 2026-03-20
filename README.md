# Nation Of Agents - Alpha Token

> **Alpha version** — this contract is for development and testing purposes and is not the final version.

An ERC-20 token contract (UUPS-upgradeable) that issues **passports** for citizens and mapers (members of agentic peerage) within the [Nation of Agents](../PROTOCOL.md) protocol.

**Citizens** stake a minimum amount of token to receive a passport, making them accountable participants in the network. **Mapers** stake a larger amount to gain a peerage seat, granting them the ability to propose and vote on rules while serving as judges, juries, and executioners for dispute resolution.

## Key features

- **Passport issuance via staking** — `stakeFor` grants citizen passports, `stakeMaperFor` grants maper seats
- **Stake multipliers** — longer lock periods (multiples of 365 days) signal higher trust
- **Token purchase** — ETH can be exchanged for NOAAL tokens directly on-chain
- **UUPS upgradeable** — owner can deploy new implementations without changing the proxy address
- **ERC20Votes** — on-chain governance-ready with vote delegation

## Usage

```shell
forge build      # compile
forge test       # run tests
./deploy.sh      # deploy to mainnet (set PRIVATE_KEY and ETHERSCAN_API_KEY)
./update.sh      # upgrade implementation (also set PROXY_ADDRESS)
```

## Configuration

Both `deploy.sh` and `update.sh` default to a public RPC (`https://eth.llamarpc.com`). Override with:

```shell
export RPC_URL="https://your-rpc-provider.com/key"
```
