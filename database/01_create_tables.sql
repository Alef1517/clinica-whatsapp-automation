-- ============================================
-- Schema do banco de dados - Clínica WhatsApp
-- ============================================

CREATE TABLE especialidades (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE profissionais (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    especialidade_id INTEGER NOT NULL REFERENCES especialidades(id),
    ativo BOOLEAN NOT NULL DEFAULT true,
    criado_em TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE pacientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    telefone VARCHAR(20) NOT NULL UNIQUE,
    data_nascimento DATE,
    criado_em TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE horarios_disponiveis (
    id SERIAL PRIMARY KEY,
    profissional_id INTEGER NOT NULL REFERENCES profissionais(id),
    data_hora TIMESTAMP NOT NULL,
    disponivel BOOLEAN NOT NULL DEFAULT true,
    UNIQUE (profissional_id, data_hora)
);

CREATE TABLE consultas (
    id SERIAL PRIMARY KEY,
    paciente_id INTEGER NOT NULL REFERENCES pacientes(id),
    profissional_id INTEGER NOT NULL REFERENCES profissionais(id),
    horario_id INTEGER NOT NULL UNIQUE REFERENCES horarios_disponiveis(id),
    status VARCHAR(20) NOT NULL DEFAULT 'agendado'
        CHECK (status IN ('agendado', 'confirmado', 'cancelado', 'realizado')),
    criado_em TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Índices para consultas mais rápidas (o bot vai filtrar bastante por esses campos)
CREATE INDEX idx_horarios_profissional_data ON horarios_disponiveis(profissional_id, data_hora);
CREATE INDEX idx_consultas_status ON consultas(status);
CREATE INDEX idx_pacientes_telefone ON pacientes(telefone);