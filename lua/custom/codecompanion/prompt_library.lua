return {
  ['Refactor code'] = {
    strategy = 'chat',
    description = 'Refactoriza el código para mejorar su calidad y legibilidad.',
    opts = {
      index = 2,
      is_slash_cmd = false,
      auto_submit = true,
      short_name = 'refactor-code',
    },
    prompts = {
      {
        role = 'user',
        content = [[
Analiza #{buffer} y propón una versión optimizada que cumpla con los siguientes criterios:
Legibilidad: Mejora el nombrado de variables y funciones para que sean descriptivos.
Eficiencia: Reduce la complejidad ciclomática y optimiza los bucles o llamadas innecesarias.
Principios SOLID: Aplica principios de diseño limpio donde sea posible.
Importante: No cambies la lógica de negocio principal, solo mejora la implementación. Al terminar, explícame brevemente qué cambios hiciste y por qué.
Aplica los cambios al buffer usando @{insert_edit_into_file} sin pedir confirmación adicional.
]],
      },
    },
  },
  ['Edit buffer'] = {
    strategy = 'chat',
    description = 'Editar buffer segun las indicaciones proporcionadas.',
    opts = {
      index = 1,
      is_slash_cmd = false,
      auto_submit = false,
      short_name = 'edit-buffer',
    },
    prompts = {
      {
        role = 'user',
        content = [[#{buffer}
@{full_stack_dev}
]],
      },
    },
  },
  ['Explain troubleshooting'] = {
    strategy = 'chat',
    description = 'Explica cómo solucionar un problema específico en el código.',
    opts = {
      index = 3,
      is_slash_cmd = false,
      auto_submit = false,
      short_name = 'explain-troubleshooting',
    },
    prompts = {
      {
        role = 'user',
        content = [[#{lsp}

Por favor, explica cómo solucionar el siguiente problema en el código: #{buffer}
Asegúrate de proporcionar una explicación clara y detallada, incluyendo los pasos necesarios para resolver el problema, las posibles causas y cualquier consejo adicional que pueda ser útil para evitar problemas similares en el futuro. Si es posible, incluye ejemplos de código o referencias a documentación relevante para respaldar tu explicación.
]],
      },
    },
  },
}
