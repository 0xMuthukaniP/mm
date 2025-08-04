import { VersionedTransaction } from '@solana/web3.js'
import axios from 'axios'
import { Bundle as JitoBundle } from 'jito-ts/dist/sdk/block-engine/types.js'
import { JITO_FRANKFURT_API_URL } from '../config/jito'
import { BundleResult, BundleStatusResult } from '../types/jito'
import { sleepTime } from '../utils/common'
import { SearcherClient } from 'jito-ts/dist/sdk/block-engine/searcher'

export async function getBundleStatuses(bundleId: string): Promise<any> {
  const data = JSON.stringify({
    query: `query getBundleById($id: String!) {
    getBundle(req: {id: $id}) {
      bundle {
        uuid
        timestamp
        validatorIdentity
        transactions
        slot
        status
        landedTipLamports
        signer
        __typename
      }
      __typename
    }
  }`,
    variables: { id: bundleId }
  })

  const config = {
    method: 'post',
    maxBodyLength: Infinity,
    url: 'https://explorer.jito.wtf/gqlproxy',
    headers: {
      accept: '*/*',
      'content-type': 'application/json',
      origin: 'https://explorer.jito.wtf',
      priority: 'u=1, i',
      'sec-ch-ua-mobile': '?0',
      'sec-fetch-dest': 'empty',
      'sec-fetch-mode': 'cors',
      'sec-fetch-site': 'same-origin'
    },
    data: data
  }
  let response
  try {
    response = await axios.request(config)
  } catch (error) {
    console.log('Error getting bundle status:', error)
    return null
  }

  if (response.data.data == null) {
    return null
  } else {
    return response.data.data.getBundle.bundle
  }
}

export async function getBundleStatuses2(bundleId: string): Promise<any> {
  const url = 'https://explorer.jito.wtf/api/graphqlbundleonlyproxyget'
  const query = `
    query getBundleById($id: String!) {
      getBundle(req: {id: $id}) {
        bundle {
          uuid
          timestamp
          validatorIdentity
          transactions
          slot
          status
          landedTipLamports
          signer
          __typename
        }
        __typename
      }
    }
    `

  const variables = {
    id: bundleId
  }

  let response
  try {
    response = await axios.get(url, {
      params: {
        query: query,
        operationName: 'getBundleById',
        variables: JSON.stringify(variables)
      }
    })
  } catch (error) {
    console.log('Error getting bundle status:', error)
    return null
  }

  if (response.data.data == null) {
    return null
  } else {
    return response.data.data.getBundle.bundle
  }
}

export async function getSucessBundle(bundleIds: string[]): Promise<string> {
  for (let i = 0; i < 10; i++) {
    for (let j = 0; j < bundleIds.length; j++) {
      const res = await getBundleStatuses(bundleIds[j])
      if (res != null) {
        return bundleIds[j]
      }
    }
    await sleepTime(500)
  }
  return 'null'
}

export async function sendBundleWithTxsNoWaitResultByGrpc(
  searcherClient: SearcherClient,
  bundledTxns: VersionedTransaction[]
): Promise<BundleStatusResult | null> {
  const maxRetries = 1
  for (let attempts = 1; attempts <= maxRetries; attempts++) {
    try {
      const bundleIdResult = await searcherClient.sendBundle(new JitoBundle(bundledTxns, 10))
      const bundleId = bundleIdResult.ok ? bundleIdResult.value : null
      if (!bundleId) return null
      return {
        transactionsHash: [''],
        bundleId,
        slot: 0,
        timestamp: 0,
        attempts: attempts
      }
    } catch (error) {
      const err = error as any
      if (attempts === maxRetries) {
        return null
      } else {
        await sleepTime(100)
      }
    }
  }
  return null
}

export async function sendBundleNoWaitResultByRpc(
  serializedTransactions: string[]
): Promise<BundleStatusResult | null> {
  let attempts = 0
  const maxRetries = 3
  let bundleId
  while (attempts < maxRetries) {
    try {
      bundleId = await sendJitoBundleByRpc(serializedTransactions)
      return {
        transactionsHash: [''],
        bundleId: bundleId || '',
        slot: 0,
        timestamp: 0,
        attempts: attempts
      }
    } catch (error) {
      const err = error as any
      attempts += 1

      if (attempts >= maxRetries) {
        return {
          transactionsHash: [''],
          bundleId: bundleId || '',
          slot: 0,
          timestamp: 0,
          attempts: attempts
        }
      }
      // Optional: Add a delay before retrying (e.g., 1 second)
      await new Promise(resolve => setTimeout(resolve, 500))
    }
  }
  return null
}

async function sendJitoBundleByRpc(serializedTransactions: string[]): Promise<string> {
  const response = await axios.post(
    JITO_FRANKFURT_API_URL + '/api/v1/bundles',
    {
      jsonrpc: '2.0',
      id: Date.now(),
      method: 'sendBundle',
      params: [serializedTransactions]
    },
    {
      headers: { 'Content-Type': 'application/json' }
    }
  )

  if (response.data.error) {
    throw new Error(`Error sending bundles: ${JSON.stringify(response.data.error, null, 2)}`)
  }

  return response.data.result
}

export async function sendBundleNoWaitResult(
  searcherClient: SearcherClient,
  bundle: JitoBundle
): Promise<BundleStatusResult | null> {
  let attempts = 0
  const maxRetries = 5
  while (attempts < maxRetries) {
    try {
      const bundleIdResult = await searcherClient.sendBundle(bundle)
      const bundleId = bundleIdResult.ok ? bundleIdResult.value : null
      if (!bundleId) return null
      return {
        transactionsHash: [''],
        bundleId,
        slot: 0,
        timestamp: 0,
        attempts
      }
    } catch (error) {
      const err = error as any
      attempts += 1

      if (attempts >= maxRetries) {
        return null
      }
      // Optional: Add a delay before retrying (e.g., 1 second)
      await new Promise(resolve => setTimeout(resolve, 500))
    }
  }
  return null
}

export async function sendBundleWithTxs(
  searcherClient: SearcherClient,
  bundledTxns: VersionedTransaction[]
): Promise<BundleStatusResult | null> {
  try {
    let attempts = 0
    const bundleIdResult = await searcherClient.sendBundle(new JitoBundle(bundledTxns, 10))
    const bundleId = bundleIdResult.ok ? bundleIdResult.value : null
    if (!bundleId) return null

    for (let i = 0; i < 10; i++) {
      const res = await getBundleStatuses(bundleId)
      if (res != null) {
        const slot = res.slot
        const transactions = res.transactions
        const timestamp = res.timestamp

        return {
          transactionsHash: transactions,
          bundleId,
          slot,
          timestamp,
          attempts
        }
      }
      await sleepTime(2000)
    }
    return null
  } catch (error) {
    const err = error as any

    if (err?.message?.includes('Bundle Dropped, no connected leader up soon')) {
    } else {
    }

    return null
  }
}

export async function sendBundle(
  searcherClient: SearcherClient,
  bundle: JitoBundle
): Promise<BundleStatusResult | null> {
  try {
    let attempts = 0
    const bundleIdResult = await searcherClient.sendBundle(bundle)
    const bundleId = bundleIdResult.ok ? bundleIdResult.value : null
    if (!bundleId) return null

    for (let i = 0; i < 10; i++) {
      const res = await getBundleStatuses(bundleId)
      // log.info("get bundle status res", res)
      if (res != null) {
        const slot = res.slot
        const transactions = res.transactions
        const timestamp = res.timestamp

        return {
          transactionsHash: transactions,
          bundleId,
          slot,
          timestamp,
          attempts
        }
      }
      await sleepTime(2000)
    }
    return null
  } catch (error) {
    const err = error as any

    if (err?.message?.includes('Bundle Dropped, no connected leader up soon')) {
    } else {
    }

    return null
  }
}

export async function getRecentBundles(start: Date, end: Date): Promise<BundleResult[] | null> {
  const startTime = formatToISO8601WithTimezoneOffset(start)
  const endTime = formatToISO8601WithTimezoneOffset(end)

  const url = 'https://explorer.jito.wtf/api/graphqlproxyget'
  const query = `
    query getBundleHistory($start: String!, $end: String!, $sortField: String!) {
      getBundlesFiltered(
        req: {
          bucketType: DAILY,
          rangeFilter: {start: $start, end: $end},
          sortBy: {field: $sortField, order: ASC},
          limit: 750
        }
      ) {
        bundles {
          uuid
          timestamp
          validatorIdentity
          transactions
          slot
          status
          landedTipLamports
          transactions
          signer
          __typename
        }
        __typename
      }
    }
  `

  const variables = {
    start: startTime,
    end: endTime,
    sortField: 'TIPS'
  }

  let response
  try {
    response = await axios.get(url, {
      params: {
        query: query,
        operationName: 'getBundleHistory',
        variables: JSON.stringify(variables)
      }
    })
  } catch (error) {
    return null
  }
  const bundles = response.data.data.getBundlesFiltered.bundles as BundleResult[]

  if (response.data == null) {
    return null
  } else {
    return bundles
  }
}

export function formatToISO8601WithTimezoneOffset(date: Date): string {
  const year = date.getUTCFullYear()
  const month = String(date.getUTCMonth() + 1).padStart(2, '0')
  const day = String(date.getUTCDate()).padStart(2, '0')
  const hours = String(date.getUTCHours()).padStart(2, '0')
  const minutes = String(date.getUTCMinutes()).padStart(2, '0')
  const seconds = String(date.getUTCSeconds()).padStart(2, '0')
  return `${year}-${month}-${day}T${hours}:${minutes}:${seconds}Z`
}

export async function getMinBundleRecent(): Promise<number> {
  const startTime = new Date(Date.now() - 1000 * 60 * 1)
  const endTime = new Date(Date.now())

  const response = await getRecentBundles(startTime, endTime)
  if (response == null) {
    return 0
  }
  const filetedBundles = response.filter(
    bundle => bundle.landedTipLamports !== 0 && bundle.transactions.length > 1
  )

  let allLandedTipLamports = 0
  const _minLandedTipBundle = filetedBundles.reduce((min, bundle) => {
    allLandedTipLamports += bundle.landedTipLamports

    return bundle.landedTipLamports < min.landedTipLamports && bundle.landedTipLamports !== 0
      ? bundle
      : min
  }, filetedBundles[0])

  const ave = Math.floor(allLandedTipLamports / filetedBundles.length)

  return ave
}

export async function getBundleByTransactionId(transactionId: string) {
  const url = 'https://explorer.jito.wtf/api/graphqlbundleonlyproxyget'
  const query = `
    query GetBundleByTransactionId($transactionId: String!) {
      getBundleByTransactionId(
        req: {
          transactionId: $transactionId,
        }
      ) {
        bundle {
          uuid
          timestamp
          validatorIdentity
          transactions
          slot
          status
          landedTipLamports
          signer
          __typename
        }
        __typename
      }
    }
  `

  const variables = {
    transactionId: transactionId
  }

  let response
  try {
    response = await axios.get(url, {
      params: {
        query: query,
        operationName: 'GetBundleByTransactionId',
        variables: JSON.stringify(variables)
      }
    })
  } catch (error) {
    // log.info('Error getting bundle status:', error);
    return null
  }

  if (response.data.data == null) {
    // log.error('can not get recent bundles, error: ', response.data.error);
    return null
  } else {
    // log.info('get bundle data', response.data.data.errors);
    const bundle = response.data.data.getBundleByTransactionId.bundle as BundleResult
    return bundle
  }
}
