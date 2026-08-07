CREATE TABLE conversa_estado (
    telefone VARCHAR(20) PRIMARY KEY,
    etapa VARCHAR(30) NOT NULL,
    especialidade_id INTEGER REFERENCES especialidades(id),
    profissional_id INTEGER REFERENCES profissionais(id),
    horario_id INTEGER REFERENCES horarios_disponiveis(id),
    atualizado_em TIMESTAMP NOT NULL DEFAULT NOW()
);