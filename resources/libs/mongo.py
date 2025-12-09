from pymongo import MongoClient
from robot.api.deco import keyword

# Conexão com MongoDB Atlas
# Ajuste a string conforme seu ambiente, se necessário.
client = MongoClient('mongodb+srv://qax:xperience@markx.yjfhlos.mongodb.net/markX?')

# Seleciona o Banco de Dados
db = client['markX']

@keyword('Remove task from database')
def remove_task_by_name(task_name: str):
    """Remove todas as tarefas com texto igual a task_name da coleção tasks."""
    collection = db['tasks']

    query = { 'text': task_name }
    collection.delete_many(query)

    # Loga no console/report do Robot
    print('Removendo a tarefa ' + task_name)

