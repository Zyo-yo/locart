# Locart

Locart is a Rails storefront for Manitoba-made goods. Customers can browse the catalog,
manage a cart, and review province-specific taxes before placing an order.

## Run Locart locally

Use Ruby 3.4.10 with Bundler, PostgreSQL, and libvips for product image variants.
On Windows, run these commands from Ubuntu in WSL.

Start PostgreSQL. On Ubuntu, use `sudo service postgresql start` and verify it
with `pg_isready`. Rails uses a local PostgreSQL socket by default. If PostgreSQL
reports that your role does not exist on a fresh setup, run
`sudo -u postgres createuser --createdb "$USER"` once.

From the project directory, install dependencies, create the database, and start Rails.

```bash
bundle install
bin/rails db:prepare
bin/rails server
```

Open the [storefront](http://localhost:3000/). On a fresh database, the seed
data provides the catalog, provinces, and About and Contact pages.

## Create a local admin

From a second terminal in the project directory, run the development seed task
with a username, email, and a password you enter privately.

```bash
read -rsp 'Choose a local admin password: ' LOCART_ADMIN_PASSWORD
echo
LOCART_ADMIN_USERNAME=locart_admin LOCART_ADMIN_EMAIL=admin@example.test \
  LOCART_ADMIN_PASSWORD="$LOCART_ADMIN_PASSWORD" bin/rails db:seed
unset LOCART_ADMIN_PASSWORD
```

Sign in at [Admin](http://localhost:3000/admin) using the username and password
you set.

## Try a Stripe sandbox payment

In a separate terminal, start `stripe listen --forward-to http://localhost:3000/stripe/webhook`
with the Stripe CLI signed into your sandbox. Keep the listener running. Set
`STRIPE_SECRET_KEY` to your sandbox API key and `STRIPE_WEBHOOK_SECRET` to the
signing secret printed by the listener in the terminal that starts Rails.
Restart Rails there and open a pending order to start its test payment.

## Run targeted tests

```bash
bin/rails test test/models/page_test.rb test/integration/checkout_flow_test.rb test/integration/order_visibility_test.rb
```
