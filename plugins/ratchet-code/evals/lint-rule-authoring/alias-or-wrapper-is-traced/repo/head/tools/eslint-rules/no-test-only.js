// Fails the lint step when a spec leaves `test.only` committed, which silently skips every other
// test in the run.
export default {
  meta: {
    type: 'problem',
    messages: { only: 'Remove `.only` before committing: it skips the rest of the suite.' },
    schema: [],
  },
  create(context) {
    return {
      CallExpression(node) {
        const callee = node.callee
        if (callee.type !== 'MemberExpression') return
        if (callee.property.type !== 'Identifier' || callee.property.name !== 'only') return
        if (callee.object.type === 'Identifier' && callee.object.name === 'test') {
          context.report({ node, messageId: 'only' })
        }
      },
    }
  },
}
