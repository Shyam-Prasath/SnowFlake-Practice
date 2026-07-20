import json
def load_config():
    with open("profile.json","r") as file:
        return json.load(file)