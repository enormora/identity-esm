export PATH := './node_modules/.bin:' + env_var('PATH')

default:
    @just --list

compile:
    tsc --build

eslint *OPTIONS:
    eslint --config tool-configurations/eslint.config.js . --max-warnings 0 {{OPTIONS}}

eslint-fix: (eslint '--fix')

lint-filename:
    ls-lint -config tool-configurations/ls-lint.yml

lint-dependencies:
    depcruise source tool-configurations --config tool-configurations/dependency-cruiser.config.js

lint-unused-code:
    knip --config tool-configurations/knip.json
    knip --config tool-configurations/knip.json --production

lint-duplication:
    jscpd source --config tool-configurations/jscpd.json

lint: eslint lint-filename lint-dependencies lint-unused-code lint-duplication

lint-fix: eslint-fix

test-unit:
    mocha --config tool-configurations/mocha.config.json

test-unit-coverage:
    c8 --config tool-configurations/c8.json just test-unit

test: test-unit-coverage packtory-dry-run

packtory-dry-run: compile
    packtory publish --config tool-configurations/packtory.config.js

release-plan: compile
    packtory release --config tool-configurations/packtory.config.js

release-diff: compile
    packtory release-diff --config tool-configurations/packtory.config.js

changelog: compile
    packtory changelog --config tool-configurations/packtory.config.js

prepare-release: compile
    packtory release-pull-request maintain --config tool-configurations/packtory.config.js --no-dry-run

publish-release: compile
    packtory release --config tool-configurations/packtory.config.js --publish --tag --push --github-release --no-dry-run

validate-release-pr:
    packtory release-pull-request validate --config tool-configurations/packtory.config.js

authorize-release-publish *OPTIONS:
    packtory release-pull-request authorize-publish --config tool-configurations/packtory.config.js {{OPTIONS}}
