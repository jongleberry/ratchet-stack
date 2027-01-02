import { useState } from 'react'
import { AppShell } from '../layout/AppShell'
import { ConversationList } from './ConversationList'
import { ConversationPane } from './ConversationPane'

export function InboxPage() {
  const [openId, setOpenId] = useState<string | null>(null)
  return (
    <AppShell>
      <ConversationList onOpen={setOpenId} />
      {openId && <ConversationPane id={openId} />}
    </AppShell>
  )
}
