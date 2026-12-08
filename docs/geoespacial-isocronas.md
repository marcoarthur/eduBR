# Isócronas (F5, desenho)

## Estado atual
`isocronas_escola()` é um stub informativo (erro guiado). Não há cálculo nem armazenamento de isócronas no `eduBR`.

## Opções de arquitetura (a decidir)
1. **Pré-cálculo em pipeline (EduMaps):** gerar polígonos/linhas offline (OSRM/Valhalla ou fornecedor), armazenar em PostGIS, expor via tabela/materialização e no `eduBR` como consulta (similar a IVET). Prós: previsível, auditável. Contras: custo de computação/atualização.
2. **On-demand via API externa:** chamar serviço em tempo real. Prós: flexível. Contras: latência, custo, termos de uso, variabilidade e necessidade de cache.

## Checklist antes de implementar
- Licenças de dados de rede viária e do motor de roteamento.
- Modo de deslocamento (a pé, carro, transporte público) e população-alvo (aluno, gestor) — definir escopo.
- SRID/CRS de saída, versão do grafo, frequência de atualização.
- Armazenamento (tabela por escola/raio-tempo, ou tiles) e tamanho esperado.

## Integração no pacote (hipótese)
- Nova função `isocronas_escola()` que retorna `eduBR` lazy ou `sf` (com aviso de custo), ou apenas metadados + link para artefato — a definir após arquitetura.
