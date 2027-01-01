import useSWR from 'swr'
import { fetcher } from '../lib/api'
import type { Conversation } from '../lib/types'

/** The last five open conversations, on every page. */
export function RecentConversations() {
  const { data } = useSWR<{ items: Conversation[] }>('/api/me/recent-conversations', fetcher)
  return (
    <nav aria-label="Recent">
      {data?.items.map((c) => (
        <a key={c.id} href={`/inbox/${c.id}`}>
          {c.subject}
        </a>
      ))}
    </nav>
  )
}
