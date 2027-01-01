import type { ReactNode } from 'react'
import { RecentConversations } from './RecentConversations'
import { TopBar } from './TopBar'

export function AppShell({ children }: { children: ReactNode }) {
  return (
    <>
      <TopBar />
      <RecentConversations />
      <main>{children}</main>
    </>
  )
}
