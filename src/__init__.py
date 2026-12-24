# The project's Python: hooks, agent tools, routes, scheduler tasks, custom providers.
# Add a module per area (tools.py, routes.py, tasks.py, providers.py) with its own
# register(kirak), and call it below. A module that grows can become a package
# (hooks.py -> hooks/__init__.py) without changing its imports.
from src import hooks


def register(kirak):
    """main.py passes this to create_kirak_app(on_kirak_ready=...): it runs once Kirak is
    ready and before the routers are mounted."""
    hooks.register(kirak)
