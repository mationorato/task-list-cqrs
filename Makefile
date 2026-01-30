.PHONY: setup setup-backend setup-frontend backend frontend dev clean

# Setup everything
setup: setup-backend setup-frontend

# Setup backend (Elixir/Phoenix)
setup-backend:
	mix deps.get
	mix event_store.create
	mix event_store.init
	mix ecto.create
	mix ecto.migrate

# Setup frontend (React/Vite)
setup-frontend:
	cd frontend && npm install

# Run backend only
backend:
	mix phx.server

# Run frontend only
frontend:
	cd frontend && npm run dev

# Run both (requires two terminals, or use this with & for background)
dev:
	@echo "Run 'make backend' in one terminal and 'make frontend' in another"

# Reset databases (WARNING: destroys all data)
clean:
	mix ecto.drop
	mix event_store.drop
