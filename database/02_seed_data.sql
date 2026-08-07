-- ============================================
-- Dados de teste - Clínica WhatsApp
-- ============================================

-- Especialidades
INSERT INTO especialidades (nome) VALUES
    ('Clínico Geral'),
    ('Dermatologia'),
    ('Pediatria'),
    ('Cardiologia');

-- Profissionais (vinculados às especialidades acima pelo id gerado)
INSERT INTO profissionais (nome, especialidade_id) VALUES
    ('Dra. Ana Ferreira', (SELECT id FROM especialidades WHERE nome = 'Clínico Geral')),
    ('Dr. Carlos Mendes', (SELECT id FROM especialidades WHERE nome = 'Dermatologia')),
    ('Dra. Beatriz Souza', (SELECT id FROM especialidades WHERE nome = 'Pediatria')),
    ('Dr. Rafael Lima', (SELECT id FROM especialidades WHERE nome = 'Cardiologia'));

-- Horários disponíveis (próximos 5 dias úteis, 9h às 11h, de hora em hora, para cada profissional)
INSERT INTO horarios_disponiveis (profissional_id, data_hora, disponivel)
SELECT
    p.id,
    (CURRENT_DATE + dia_offset * INTERVAL '1 day') + (hora || ':00')::TIME,
    true
FROM profissionais p
CROSS JOIN generate_series(1, 5) AS dia_offset
CROSS JOIN unnest(ARRAY[9, 10, 11]) AS hora;

-- Um paciente de teste
INSERT INTO pacientes (nome, telefone, data_nascimento) VALUES
    ('João Teste', '5581999999999', '1990-05-15');