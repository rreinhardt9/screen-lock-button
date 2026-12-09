from flask import Flask, render_template, jsonify
import subprocess

app = Flask(__name__)


@app.route("/")
def index():
    return render_template("index.html")


@app.route("/lock", methods=["POST"])
def lock():
    try:
        result = subprocess.run(
            ["loginctl", "lock-sessions"], capture_output=True, text=True
        )
    except FileNotFoundError:
        return jsonify(ok=False, error="loginctl not found"), 500

    if result.returncode != 0:
        return jsonify(ok=False, error=result.stderr.strip()), 500
    return jsonify(ok=True)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
