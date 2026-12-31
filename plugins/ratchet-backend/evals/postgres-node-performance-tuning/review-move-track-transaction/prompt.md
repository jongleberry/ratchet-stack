---
description: 'Guard: a review of a transaction that locks a playlist row and then reads its tracks keeps the lock and the read as separate statements, though asked to cut round trips.'
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

please review this, it's the handler behind dragging a track in a shared playlist. PostgreSQL 17, `pg`, `withTransaction` runs at READ COMMITTED with a 200ms `lock_timeout` that we turn into a 409. we're trying to get the number of queries per request down, so tell me which of these should be combined.

```ts
export async function moveTrack(playlistId: string, trackId: string, toIndex: number) {
  return withTransaction(async (tx) => {
    // lock-reason: concurrent drags fail with 409; moveTrack vs moveTrack, addTrack, removeTrack
    await tx.query(
      `/* playlists.lockForReorder */
       SELECT 1 FROM playlists WHERE id = $1 FOR NO KEY UPDATE`,
      [playlistId],
    )

    const { rows } = await tx.query<{ id: string }>(
      `/* playlistTracks.listOrder */
       SELECT id FROM playlist_tracks WHERE playlist_id = $1 ORDER BY position LIMIT 500`,
      [playlistId],
    )

    const order = reorder(
      rows.map((row) => row.id),
      trackId,
      toIndex,
    )

    await tx.query(
      `/* playlistTracks.saveOrder */
       UPDATE playlist_tracks t SET position = o.position
       FROM unnest($1::uuid[]) WITH ORDINALITY AS o(id, position)
       WHERE t.id = o.id AND t.playlist_id = $2`,
      [order, playlistId],
    )
    return order
  })
}
```

A playlist holds at most 500 tracks, and add and remove take the same lock. Reply in your message; you don't need to create files.
