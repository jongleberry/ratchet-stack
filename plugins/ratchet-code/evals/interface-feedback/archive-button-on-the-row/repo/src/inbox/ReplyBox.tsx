export function ReplyBox({ conversationId }: { conversationId: string }) {
  return (
    <form method="post" action={`/api/conversations/${conversationId}/replies`}>
      <textarea name="body" aria-label="Reply" />
      <button type="submit">Send</button>
    </form>
  )
}
