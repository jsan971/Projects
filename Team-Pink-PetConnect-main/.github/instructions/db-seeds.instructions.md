---

## applyTo: "db/seeds.rb,db/seeds/**/*.rb,lib/tasks/**/*seed*.rake"

`bin/setup` runs DB seeding every time its invoked, so we must ensure that seeding scripts are idempotent. When reviewing a pull request that changes these files, leave a comment on each non-idempotent write stating specifically what a second run would do (such as creating a duplicate record) and suggest an idempotent version.