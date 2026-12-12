from flask import Flask

app = Flask(__name__)


@app.get("/")
def index():
    return "<h1>Flask</h1><p>Dmitry Rusanov | PMI4 | PR13</p>\n"
