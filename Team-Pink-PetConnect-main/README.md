# Summary

CSCE 606 Fall 26' Project 2  
**Team**: Pink  
**Project**: PetConnect  

**Team Members**

- Fabiola Nino
- David Gomez
- Bansari Patel
- Mario Bolivar
- Bolu Owolana
- Jacob Sanchez

# App Description

PetConnect is a web-based pet adoption management platform that connects animal shelters with people looking to adopt pets. Shelters can create and manage available pet listings and review adoption applications, while prospective adopters can browse pets, save favorites, submit applications, and track their application status. The platform is designed to make the adoption process easier to organize and more transparent for both shelters and adopters.

# How to Run

1. Make sure you have ruby as well as the ruby version pinned in `.ruby-version` (4.0.9) installed
2. You can run the convenience scripts `./setup.ps1` (Windows) or `./setup.sh` (macOS/Linux) to get the below automatically setup for you:
  - checks that appropriate .ruby-version is installed 
  - `bundle install`
  - setup pre-commit hook for the local repo instance
  - create + prep the local SQLite DB (you can use --reset to wipe the local db)
  - preps + seeds the database
  - clear logs/tmp files
  - start dev server `rails server` (you can omit this step using --skip-server)

# Live application instance via Heroku. 

Url: https://petconnect-fe8c4f4604f7.herokuapp.com/

# Test Accounts and Data

## Development

The setup script seeds your local database. Log in at `/login` with any of these accounts.

| Role | Name | Email | Password | Shelter |
|------|------|-------|----------|---------|
| Admin | Fabiola Nino | fl0werfabi@tamu.edu | fl0werfabi | |
| Admin | Mario Bolivar Pando | mbolivar@tamu.edu | mbolivar | |
| Admin | Jacob Sanchez | jsan97@tamu.edu | jsan97password | |
| Shelter staff | Taylor Staff | taylor.austin@example.com | password123 | Austin Animal Center |
| Shelter staff | Riley Staff | riley.aggieland@example.com | password123 | Aggieland Pet Shelter |
| Adopter | Casey Adopter | casey@example.com | password123 | |
| Adopter | Morgan Adopter | morgan@example.com | password123 | |
| Adopter | Quinn Adopter | quinn@example.com | password123 | |
| Admin | Dana Demo Admin | demo.admin@example.com | password123 | |
| Shelter admin | Avery Austin Admin | avery.austin.admin@example.com | password123 | Austin Animal Center |
| Shelter admin | Jamie Aggieland Admin | jamie.aggieland.admin@example.com | password123 | Aggieland Pet Shelter |
| Shelter admin | Harper Hill Country Admin | harper.hillcountry.admin@example.com | password123 | Hill Country Paws Rescue |
| Shelter staff | Sam Austin Staff | sam.austin@example.com | password123 | Austin Animal Center |
| Shelter staff | Drew Aggieland Staff | drew.aggieland@example.com | password123 | Aggieland Pet Shelter |
| Adopter | Sky Adopter | sky@example.com | password123 | |
| Adopter | Jordan Adopter | jordan@example.com | password123 | Austin Animal Center, Hill Country Paws Rescue |

The seeds and migration also create these pets and applications:

| Shelter | Pets | Applications |
|---------|------|--------------|
| Austin Animal Center | Buddy, Luna, Copper (pending), Pepper, Mochi, Tank (pending), Clover, Oliver (adopted) | Casey for Buddy, Casey for Luna, Quinn for Luna, Casey for Pepper, Morgan for Copper |
| Aggieland Pet Shelter | Milo, Cleo, Maverick, Daisy, Smokey (pending), Poppy, Rocky (adopted), Hazel | Morgan for Milo, Quinn for Cleo, Quinn for Maverick, Jordan for Maverick, Sky for Smokey |
| Hill Country Paws Rescue | Willow, Ziggy, Penny (pending) | Jordan for Willow |



# DevEx



## TDD

We've setup Guard + RSpec + Cucumber for iterative TDD. Additionally, we decided to use [simplecov](https://github.com/simplecov-ruby/simplecov) for code coverage analysis ensuring >80% overall coverage. 

## Static Code Analysis (SCA)

We're using SCA tooling to cover our codebase holistically:

- Rubocop: Catches mostly linting offenses and most can be autofixed via `bin/rubocop -a`
  - Includes Rails, Performance, and RSpec
- ERB Lint: Catches .erb specific linting offenses `bin/erb_lint --lint-all -a`)
- RubyCritic: Catches code smells, maintainability ratings, and duplication type offenses. (`bin\rubycritic`) Can view reports under `tmp/rubycritic/overview.html`
- SimpleCov: Bubbles up and aggregates code coverage (`bin/coverage`). Can view reports under `coverage/*/index.html`
- Brakeman: Bubbles up security issues/smells (`bin/brakeman`). Can generate report via `bin/brakeman -o tmp/brakeman.html`
- bundler-audit: bubbles up gems in our GemFile.lock with known vulns (`bin/bundler-audit`).

All of these are built into our DevEx and run during our:

- pre-commit hook
- GitHub CI
- Adhoc via cli invocations

You can also run all manually via: `bin/ci`

## Pre-commit hook:

We also setup a pre-commit [Git Hook](https://git-scm.com/book/ms/v2/Customizing-Git-Git-Hooks) that runs all the same SCA checks for a quicker feedback loop (without having to wait for CI to finish + iterate). 

After you clone, you can run the `setup` convenience script or `git config core.hooksPath .githooks` to get the pre-commit hook running on your machine.

## GitHub Actions CI:

Similarly, we also setup GitHub Actions to run a quick job on the Linux free tier that ensures the same verifications as above during PRs and commits to main.

Additionally, we also have a deployment stage to heroku on commits on `main` to ensure that our app is accessible for the team and for the TAs/professor during grading.  

## General Development:

As you're modifying code, you can keep a rails dev server session going to reload and test code on the fly. (See setup script).

The pre-commit githook will make sure that your local changes are in good shape, but as a safeguard, GitHub Actions CI will also enforce our quality gates.

You'll want to be sure to:

- adhere to and address SCA detected offenses (rubocop (rails/performance), rubycritic, erb-lint) offenses 
- have proper coverage across both RSpec and cucumber scenarios and their related step definitions.

After tests run, you can open the `coverage/index.html` file in a browser to see which code lines are covered/uncovered.

Your typical TDD loop for a new vertically-sliced feature you're working on should look something like:

1. Write the acceptance tests via Cucumber scenarios and step deifinitions using `features/xxx.feature` and `bin/cucumber` to validate. Use Capybara to get  and fill in the step definitions then implement the .erb.html view(s).
2. Next (and likely in parallel) you'll want to go down a level to write your spec for the feature testing the behavior of your `.rb` code. e.g. `spec/xxx.rb`.
3. Implement your code and watch your tests turn green
4. Refactor as needed once your tests are green
5. Add more tests (edge cases etc) to get >80% coverage
6. Run `bin/ci` or let the pre-commit hook run a final validation for you to make sure all SCA is green and commit your changes

