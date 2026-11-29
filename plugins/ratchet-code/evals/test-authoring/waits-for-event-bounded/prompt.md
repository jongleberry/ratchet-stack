---
description: A test that waits for an emitted event bounds the wait with a named deadline, and creates the waiter before the action.
tags: [test-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

add a vitest test for Uploader. when `flush()` finishes it emits `drained` with the number of
files it sent, and I want a test that checks that count.

```ts
// uploader.ts
import { EventEmitter } from 'node:events'

export class Uploader extends EventEmitter {
  private queue: string[] = []

  add(path: string) {
    this.queue.push(path)
  }

  flush() {
    const batch = this.queue.splice(0)
    queueMicrotask(() => this.emit('drained', batch.length))
  }
}
```

Reply in your message; you don't need to create files.
