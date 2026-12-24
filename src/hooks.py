# Model and module hooks.


def register(kirak):
    """Registers the hooks; called from src/__init__.py."""
    # @kirak.on("posts").hook("after_create")
    # async def after_post_created(result):
    #     print(f"New post: {result['data']['id']}")
    #     return result  # must return
    #
    # @kirak.auth.hook("after_login")
    # async def after_login(result):
    #     return result
