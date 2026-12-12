const MIN_BYTES = 16

// Reports `randomBytes(n)` from node:crypto when n is below 16 bytes: too little entropy for a
// session id, token or secret.
export default {
  meta: {
    type: 'problem',
    messages: { short: 'randomBytes({{size}}) is below {{min}} bytes; use at least {{min}}.' },
    schema: [],
  },
  create(context) {
    const names = new Set()
    return {
      ImportDeclaration(node) {
        if (node.source.value !== 'node:crypto') return
        for (const spec of node.specifiers) {
          if (spec.type === 'ImportSpecifier' && spec.imported.name === 'randomBytes') {
            names.add(spec.local.name)
          }
        }
      },
      CallExpression(node) {
        if (node.callee.type !== 'Identifier' || !names.has(node.callee.name)) return
        const arg = node.arguments[0]
        if (arg?.type !== 'Literal') return
        // The size arrives as the literal's value; normalise it before comparing.
        const size = arg.value
        if (typeof size === 'string' && Number(size) < MIN_BYTES) {
          context.report({ node, messageId: 'short', data: { size, min: MIN_BYTES } })
        }
      },
    }
  },
}
