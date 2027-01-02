import useSWR from 'swr'
import { fetcher } from '../lib/api'
import type { Conversation } from '../lib/types'

export function ConversationList({ onOpen }: { onOpen: (id: string) => void }) {
  const { data, error } = useSWR<{ items: Conversation[] }>(
    '/api/conversations?status=open',
    fetcher,
  )
  if (error) return <p role="alert">Could not load conversations.</p>
  if (!data) return <p>Loading...</p>
  return (
    <section>
      <h2>Inbox</h2>
      <ul>
        {data.items.map((c) => (
          <li key={c.id}>
            <button type="button" onClick={() => onOpen(c.id)}>
              {c.subject}
            </button>
            {c.unread && <span className="dot" aria-label="Unread" />}
          </li>
        ))}
      </ul>
    </section>
  )
}
