# Changelog

## 1.2.0 (8)

### Correções
- Sessão mantida ao reabrir o app: usuários autenticados vão direto para as unidades
- Campo de placa volta a ser um texto único, permitindo sugestões de placas já digitadas no teclado do Android

## 1.2.0 (7)

### Correções
- Correção do campo de documento vazio no relatório ao preencher automaticamente o último condutor
- Melhorias de compatibilidade com Android 15 (exibição de ponta a ponta)
- Remoção de código não utilizado no reconhecimento de placas

## 1.2.0 (6)

### Melhorias
- Leitura de placas mais rápida e precisa no Android (ML Kit on-device)
- Correção de layout na tela de login em alguns aparelhos
- Ícone de câmera oculto na tela de registro na versão web

## 1.2.0 (3)

### Novidades
- Convites por e-mail para compartilhar o acesso às unidades
- Perfis privados e verificação de e-mail obrigatória para convidados

### Melhorias
- Reforço das regras de segurança do Firestore (autorização por owner_id)
- Expiração automática do acesso de convidados
- Melhorias gerais de segurança e privacidade

### Correções
- Correção no contraste das caixas de seleção de unidade e tipo de movimentação
- Ajustes na exclusão de unidades grandes e em lote
- Correções na listagem e adição de convidados por unidade
- Exibição de erros reais ao conceder acesso
