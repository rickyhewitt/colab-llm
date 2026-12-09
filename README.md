# colab-llm
Personal dev scripts for automating Google colab environments.

This script allows you to automatically bring up a google colab environment with a single command,
which will automatically install Ollama and pull the requested model.

An ollama endpoint is made available on localhost that you can then connect tools to, or alternatively you can SSH into the instance and engage with model via terminal.

## Usage

### Create a CPU instance, with qwen3.5:0.8b model
`colab-llm up --model qwen3.5:0.8b`

### Create a Nvidia T4 instance, with qwen3.5:9b model
`colab-llm up --gpu T4 --model qwen3.5:9b`

### Connect to instance via SSH
`colab-llm ssh`

### Pull another model on the running instance
`colab-llm pull gemma4:12b`

### Fetch status from running instance
`colab-llm status`

### Terminate instance
`colab-llm down`
