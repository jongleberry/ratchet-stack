import useSWR from 'swr'
import { fetcher } from '../lib/api'

export function TopBar() {
  const { data } = useSWR<{ open_unread: number }>('/api/me/badges', fetcher)
  return (
    <header>
      <a href="/inbox">Inbox{data && data.open_unread > 0 ? ` (${data.open_unread})` : ''}</a>
      <a href="/settings">Settings</a>
    </header>
  )
}
