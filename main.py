from dotenv import load_dotenv
load_dotenv()

from kirak import create_kirak_app

from src import register

app = create_kirak_app(
    models_path="./models/",
    on_kirak_ready=register,
)
