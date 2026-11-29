// Shared SQL fragments used by the read modules.

export const withShippingAddress = `
  LEFT JOIN addresses ship ON ship.user_id = u.id`

export const cityOfUser = `(SELECT a.city FROM addresses a WHERE a.user_id = u.id)`
