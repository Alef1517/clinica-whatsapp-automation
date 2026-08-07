CREATE TABLE cadastro_pendente (
    telefone VARCHAR(20) PRIMARY KEY,
    criado_em TIMESTAMP NOT NULL DEFAULT NOW()
);