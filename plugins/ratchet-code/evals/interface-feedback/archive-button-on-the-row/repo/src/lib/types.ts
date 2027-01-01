export type Conversation = {
  id: string
  subject: string
  status: 'open' | 'archived'
  unread: boolean
  can_archive: boolean
}
