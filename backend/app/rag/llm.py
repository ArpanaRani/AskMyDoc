import ollama

def generate_answer(prompt):

    response = ollama.generate(
        model="qwen2.5:3b",
        prompt=prompt
    )

    return response["response"]