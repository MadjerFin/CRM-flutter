# WTC Challenge — App

Aplicativo mobile desenvolvido em **Flutter** para a plataforma de comunicação e CRM corporativo da WTC (World Trade Center). Projeto entregue como **Sprint 2** do Challenge FIAP.

---

## Tecnologias

| Camada | Tecnologia |
|--------|-----------|
| Framework | Flutter 3.41 / Dart 3.11 |
| Navegação | go_router 14 |
| HTTP | http + dio |
| Push Notifications | Firebase Messaging (FCM) |
| Notificações locais | flutter_local_notifications |
| Armazenamento local | SharedPreferences + FlutterSecureStorage |
| Fontes | Google Fonts (Inter) |
| UI | Material Design 3 |

---

## Funcionalidades

### Autenticação
- Login de operador e cliente com JWT
- Sessão persistente com SharedPreferences
- Registro automático de token FCM no backend

### Chat & Mensageria
- Conversas 1:1 com clientes
- Push notifications via Firebase em tempo real
- Polling automático a cada 4s para novas mensagens
- **Comandos rápidos** — digite `/` para ver atalhos:
  - `/promo` → mensagem de promoção
  - `/boleto` → mensagem de cobrança
  - `/agradecer` → agradecimento
  - `/evento` → convite para evento
  - `/info` → informações gerais

### CRM — Visão do Operador
- Lista de clientes com **setor**, **porte** e **score** visíveis
- Filtros por status: Todos | Ativo | Inativo | Prospecto | Bloqueado
- Busca textual por nome, e-mail ou empresa
- **Cadastro de novo cliente** com formulário completo
- **Perfil 360°** por cliente:
  - Dados empresariais (setor, porte, funcionários, cidade)
  - Últimas mensagens
  - Últimas campanhas recebidas
  - Tarefas abertas
  - Anotações dos operadores
- Adicionar anotações rápidas

### Campanhas Express
- Criar campanhas (PROMO, INVITE, BANNER, COMUNICADO)
- Vincular a segmento de clientes
- Salvar como rascunho ou enviar imediatamente
- Disparo via Firebase Push para todos do segmento

### Segmentos
- Criar e excluir segmentos de clientes
- Visualizar contagem de clientes por segmento

---

## Estrutura do Projeto

```
lib/
├── main.dart               # Inicialização do app + Firebase
├── firebase_options.dart   # Configuração Firebase (Android)
├── models/                 # Modelos de dados
│   ├── user_model.dart
│   ├── client_model.dart
│   ├── message_model.dart
│   ├── campaign_model.dart
│   └── segment_model.dart
├── services/               # Comunicação com a API
│   ├── api_service.dart    # HTTP client base (GET/POST/PUT/DELETE)
│   ├── auth_service.dart   # Login/logout/sessão
│   ├── client_service.dart # CRM
│   ├── message_service.dart# Chat
│   ├── campaign_service.dart# Campanhas
│   └── firebase_service.dart# Push notifications
├── screens/
│   ├── auth/
│   │   └── login_screen.dart
│   ├── chat/
│   │   ├── chat_list_screen.dart
│   │   └── chat_screen.dart
│   ├── crm/
│   │   ├── client_list_screen.dart
│   │   ├── client_detail_screen.dart
│   │   └── client_create_screen.dart
│   ├── campaigns/
│   │   ├── campaign_list_screen.dart
│   │   └── campaign_create_screen.dart
│   └── segments/
│       └── segment_list_screen.dart
├── widgets/                # Componentes reutilizáveis
│   ├── main_scaffold.dart  # Navegação inferior
│   ├── status_badge.dart
│   └── wtc_button.dart
└── utils/
    ├── app_theme.dart      # Tema e cores
    └── router.dart         # Rotas do app
```

---

## Como executar

### Pré-requisitos

- Flutter SDK 3.41+
- Android Studio (para emulador) ou celular físico Android
- Backend WTC rodando em `localhost:8080`

### Configuração Firebase

1. Crie um projeto no [Firebase Console](https://console.firebase.google.com)
2. Adicione app Android com package `com.wtc.wtc_app`
3. Baixe o `google-services.json` e coloque em `android/app/`

### Executar

```bash
# Instalar dependências
flutter pub get

# Rodar no Chrome (web)
flutter run -d chrome

# Rodar no emulador Android
flutter run -d emulator-5554

# Rodar em dispositivo físico
flutter run
```

### URL do backend

Em `lib/services/api_service.dart`:
```dart
// Web (Chrome)
static String get baseUrl => kIsWeb
    ? 'http://localhost:8080/api'       // Chrome
    : 'http://10.0.2.2:8080/api';      // Emulador Android
```

Para dispositivo físico na mesma rede Wi-Fi:
```dart
: 'http://SEU_IP_LOCAL:8080/api';
```

---

## Credenciais de teste

| Campo | Valor |
|-------|-------|
| Email | `admin2@wtc.com` |
| Senha | `admin123` |
| Role | OPERATOR (acesso total) |

---

## Rotas do App

| Rota | Tela |
|------|------|
| `/login` | Tela de login |
| `/chat` | Lista de conversas |
| `/chat/:userId` | Conversa individual |
| `/crm` | Lista de clientes |
| `/crm/new` | Cadastrar novo cliente |
| `/crm/:id` | Perfil 360° do cliente |
| `/campaigns` | Lista de campanhas |
| `/campaigns/new` | Nova campanha |
| `/segments` | Gerenciar segmentos |

---

## Diferencial Implementado

**Firebase Cloud Messaging (FCM)** — o app recebe push notifications em tempo real ao receber mensagens e campanhas. Notificações aparecem mesmo com o app em background.

---

## Equipe

Desenvolvido para o Challenge WTC — FIAP 2026.
