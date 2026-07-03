# Tech Leads Club: Take-Home Problem

## Requirements

- Ruby 4.0.2 (see `.ruby-version`)
- Rails 8.1

New to Ruby or Rails? Follow the official guide to install both:
https://guides.rubyonrails.org/install_ruby_on_rails.html

## Setup

```sh
bin/setup              # install dependencies, prepare the database, start the server
bin/setup --skip-server  # same, without booting the server
```

## Development

```sh
bin/dev                # start Rails + Tailwind CSS watcher (port 3000)
bin/rails server       # start only the Rails server
bin/rails console      # open the Rails console
```

### Previewing emails

Emails are not sent in development by default. To preview them in your browser,
enable the `dev-email` flag:

```sh
touch tmp/dev-email   # on — sent emails open in the browser via letter_opener
rm tmp/dev-email      # off
```

The flag lives in `tmp/` (gitignored) and is read at boot, so restart the
server after toggling it.

## Tests

```sh
bin/rails test                       # run all tests
bin/rails test test/path/to/test.rb  # run a single file
bin/rails test test/path/to/test.rb:27  # run the test at line 27
```

## Code quality

```sh
bin/ci                  # full CI suite (tests, linter, security analysis)
bin/rubocop             # run the linter
bin/rubocop -a          # run the linter with autocorrect
bin/brakeman            # run security analysis
```
