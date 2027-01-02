import useSWR from 'swr'
import { fetcher } from '../lib/api'
import type { Conversation } from '../lib/types'
import { ReplyBox } from './ReplyBox'

export function ConversationPane({ id }: { id: string }) {
  const { data } = useSWR<Conversation>(`/api/conversations/${id}`, fetcher)
  if (!data) return <p>Loading...</p>
  return (
    <article>
      <h2>{data.subject}</h2>
      {data.status === 'open' ? (
        <ReplyBox conversationId={id} />
      ) : (
        <p>This conversation is archived.</p>
      )}
    </article>
  )
}
