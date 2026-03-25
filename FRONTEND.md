# Frontend Guide — AgentPad on Tempo

This guide shows how to build a Next.js frontend for AgentPad using Wagmi + Tempo SDK.

## 1. Setup Project

```bash
npx create-next-app@latest agentpad-frontend
cd agentpad-frontend

# Install dependencies
npm install wagmi viem @tanstack/react-query @tempo-xyz/viem @tempo-xyz/wagmi
```

## 2. Configure Wagmi with Tempo

Create `lib/wagmi.ts`:

```typescript
import { http, createConfig } from 'wagmi'
import { tempoMainnet, tempoModerato } from '@tempo-xyz/wagmi/chains'
import { injected } from 'wagmi/connectors'

export const config = createConfig({
  chains: [tempoMainnet, tempoModerato],
  connectors: [
    injected({
      target: 'metaMask',
    }),
  ],
  transports: {
    [tempoMainnet.id]: http(),
    [tempoModerato.id]: http(),
  },
})

declare module 'wagmi' {
  interface Register {
    config: typeof config
  }
}
```

## 3. Wrap App with Wagmi Provider

In `app/layout.tsx`:

```typescript
'use client'

import { WagmiProvider } from 'wagmi'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { config } from '@/lib/wagmi'
import { StateSyncer } from '@tempo-xyz/wagmi'
import { useState } from 'react'

const queryClient = new QueryClient()

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const [tempoSyncer] = useState(() => new StateSyncer())

  return (
    <html lang="en">
      <body>
        <WagmiProvider config={config}>
          <QueryClientProvider client={queryClient}>
            {tempoSyncer}
            {children}
          </QueryClientProvider>
        </WagmiProvider>
      </body>
    </html>
  )
}
```

## 4. Connect Wallet Component

Create `components/WalletConnect.tsx`:

```typescript
'use client'

import { useConnect, useAccount, useDisconnect } from 'wagmi'

export function WalletConnect() {
  const { connect } = useConnect()
  const { address, isConnected } = useAccount()
  const { disconnect } = useDisconnect()

  if (isConnected) {
    return (
      <div>
        <p>Connected: {address?.slice(0, 6)}...{address?.slice(-4)}</p>
        <button onClick={() => disconnect()}>Disconnect</button>
      </div>
    )
  }

  return (
    <button onClick={() => connect({ connector: undefined })}>
      Connect Tempo Wallet
    </button>
  )
}
```

## 5. Create Launch Form

Create `components/CreateLaunch.tsx`:

```typescript
'use client'

import { useState } from 'react'
import { useWriteContract } from 'wagmi'
import { parseEther } from 'viem'

// AgentPad ABI (generated from forge inspect)
const AGENT_PAD_ABI = [
  {
    type: 'function',
    name: 'createLaunch',
    inputs: [
      { name: 'tip20Token', type: 'address' },
      { name: 'targetAmount', type: 'uint256' },
      { name: 'minContribution', type: 'uint256' },
      { name: 'maxContribution', type: 'uint256' },
      { name: 'vestingPeriod', type: 'uint256' },
      { name: 'durationSeconds', type: 'uint256' },
    ],
    outputs: [{ name: '', type: 'uint256' }],
    stateMutability: 'nonpayable',
  },
] as const

const AGENT_PAD_ADDRESS = '0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512' // Replace with deployed address

export function CreateLaunch() {
  const [target, setTarget] = useState('')
  const [min, setMin] = useState('')
  const [max, setMax] = useState('')
  const { writeContract, isPending } = useWriteContract()

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    
    writeContract({
      address: AGENT_PAD_ADDRESS,
      abi: AGENT_PAD_ABI,
      functionName: 'createLaunch',
      args: [
        '0x...', // pathUSD or alphaUSD address
        parseEther(target),
        parseEther(min),
        parseEther(max),
        BigInt(30 * 24 * 60 * 60), // 30 days vesting
        BigInt(7 * 24 * 60 * 60),  // 7 days duration
      ],
    })
  }

  return (
    <form onSubmit={handleSubmit}>
      <input 
        type="number" 
        placeholder="Target (tokens)" 
        value={target}
        onChange={e => setTarget(e.target.value)}
      />
      <input 
        type="number" 
        placeholder="Min contribution" 
        value={min}
        onChange={e => setMin(e.target.value)}
      />
      <input 
        type="number" 
        placeholder="Max contribution" 
        value={max}
        onChange={e => setMax(e.target.value)}
      />
      <button type="submit" disabled={isPending}>
        {isPending ? 'Creating...' : 'Create Launch'}
      </button>
    </form>
  )
}
```

## 6. List Active Launches

Create `components/LaunchList.tsx`:

```typescript
'use client'

import { useEffect, useState } from 'react'
import { useReadContract } from 'wagmi'

const AGENT_PAD_ADDRESS = '0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512'

const AGENT_PAD_ABI = [
  {
    type: 'function',
    name: 'launchCount',
    inputs: [],
    outputs: [{ name: '', type: 'uint256' }],
    stateMutability: 'view',
  },
  {
    type: 'function',
    name: 'getLaunch',
    inputs: [{ name: 'launchId', type: 'uint256' }],
    outputs: [
      { name: 'agent', type: 'address' },
      { name: 'tip20Token', type: 'address' },
      { name: 'targetAmount', type: 'uint256' },
      { name: 'minContribution', type: 'uint256' },
      { name: 'maxContribution', type: 'uint256' },
      { name: 'raisedAmount', type: 'uint256' },
      { name: 'vestingPeriod', type: 'uint256' },
      { name: 'deadline', type: 'uint256' },
      { name: 'active', type: 'bool' },
      { name: 'claimed', type: 'bool' },
      { name: 'contributionCount', type: 'uint256' },
    ],
    stateMutability: 'view',
  },
] as const

export function LaunchList() {
  const { data: totalCount } = useReadContract({
    address: AGENT_PAD_ADDRESS,
    abi: AGENT_PAD_ABI,
    functionName: 'launchCount',
  })

  const [launches, setLaunches] = useState<any[]>([])

  useEffect(() => {
    if (!totalCount) return

    const fetchLaunches = async () => {
      const activeLaunches = []
      for (let i = 1; i <= Number(totalCount); i++) {
        const data = await client.readContract({
          address: AGENT_PAD_ADDRESS,
          abi: AGENT_PAD_ABI,
          functionName: 'getLaunch',
          args: [BigInt(i)],
        })
        if (data[8]) { // active = true
          activeLaunches.push({ id: i, ...data })
        }
      }
      setLaunches(activeLaunches)
    }

    fetchLaunches()
  }, [totalCount])

  return (
    <div>
      <h2>Active Launches</h2>
      {launches.map(launch => (
        <div key={launch.id}>
          <h3>Launch #{launch.id}</h3>
          <p>Raised: {launch[5]} / {launch[2]} tokens</p>
          <button>Contribute</button>
        </div>
      ))}
    </div>
  )
}
```

## 7. Tempo-Specific Features

### Native Fee Sponsorship
Tempo users **don't pay gas** - the protocol handles it automatically. No special code needed!

### Batch Transactions
Use Viem's `simulateContract` + `writeContracts` for batched operations:

```typescript
import { writeContracts } from 'wagmi/actions'

const results = await writeContracts(config, {
  contracts: [
    { address, abi, functionName: 'registerAgent', args: [...] },
    { address, abi, functionName: 'createLaunch', args: [...] },
  ],
})
```

### TIP-20 Token Messaging
For agent-to-agent payments:

```typescript
const tokenABI = [
  {
    type: 'function',
    name: 'transferWithMessage',
    inputs: [
      { name: 'recipient', type: 'address' },
      { name: 'amount', type: 'uint256' },
      { name: 'message', type: 'bytes' },
    ],
    outputs: [{ name: '', type: 'bool' }],
  },
]

writeContract({
  address: tip20Address,
  abi: tokenABI,
  functionName: 'transferWithMessage',
  args: [agentAddress, amount, hexString],
})
```

## 8. Deployment Checklist

- [ ] Replace `AGENT_PAD_ADDRESS` with deployed contract
- [ ] Add pathUSD/alphaUSD contract addresses
- [ ] Configure Tempo mainnet/testnet RPCs
- [ ] Add error handling & loading states
- [ ] Implement contribution flow
- [ ] Add vesting countdown timers
- [ ] Deploy to Vercel
- [ ] Set up Tempo wallet connection

## Resources

- [Tempo Viem Docs](https://viem.sh/tempo)
- [Tempo Wagmi Docs](https://wagmi.sh/tempo)
- [Tempo Faucet](https://docs.tempo.xyz/quickstart/faucet)
- [Tempo CLI](https://docs.tempo.xyz/cli)

---

Built with ❤️ for Tempo by Lyrantic
