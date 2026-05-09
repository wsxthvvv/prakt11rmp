# prakt11_chat_app

Flutter-приложение для обмена сообщениями между пользователями с:

- регистрацией/авторизацией через Firebase Authentication;
- хранением пользователей и сообщений в Cloud Firestore;
- чатом в реальном времени (stream snapshots);
- поиском пользователей;
- шифрованием сообщений (AES) перед сохранением в базу.

## Что реализовано

- регистрация, вход и выход;
- сохранение профиля пользователя в коллекции `users`;
- список пользователей без текущего аккаунта;
- открытие личного диалога между двумя пользователями;
- уникальный `chatId` для пары пользователей;
- отправка только непустых сообщений;
- отображение сообщений в формате диалога;
- разделение своих/чужих сообщений по стилю;
- отображение времени сообщения;
- показ последнего сообщения в списке пользователей;
- поиск пользователей по email;
- шифрование и расшифровка текста на клиенте.

## Как запустить

1. Создайте Firebase-проект.
2. Подключите Android/iOS приложение в Firebase Console.
3. Добавьте конфигурацию:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
4. Включите:
   - Authentication -> Sign-in method -> Email/Password
   - Cloud Firestore
5. Установите зависимости:

```bash
flutter pub get
```

6. Запустите:

```bash
flutter run
```

## Рекомендуемые Firestore Rules (для учебного проекта)

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create, update: if request.auth != null && request.auth.uid == userId;
    }

    match /chats/{chatId} {
      allow read, write: if request.auth != null &&
        request.auth.uid in resource.data.participants;

      match /messages/{messageId} {
        allow read, write: if request.auth != null;
      }
    }
  }
}
```
