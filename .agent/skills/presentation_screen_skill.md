---
description: Паттерн построения экранов с BLoC: MultiBlocListener, валидация форм, вспомогательные виджеты.
---
# Паттерн: Presentation Screen Pattern

## 1. Описание и назначение
Паттерн описывает, как строятся экраны (Screens) в Presentation-слое. Экранный BLoC предоставляется через `BlocProvider` в роутере. UI реагирует на ошибки через `BlocListener`, рендеринг — через `BlocBuilder`. Навигация после успеха — только через AutoRoute (через Guards) + UserBloc, не вручную.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Контроллеры (`TextEditingController`, `FocusNode`) объявляются как приватные поля `_` и освобождаются в `dispose()`.
- **ПРАВИЛО:** Для показа ошибок используется `BlocListener<AuthBloc, AuthState>`. Для рендеринга кнопки/лоадера — `BlocBuilder`.
- **ПРАВИЛО:** При нескольких BLoC на одном экране используется `MultiBlocListener`.
- **ПРАВИЛО:** Навигация из UI после действий пользователя (вход, регистрация, выход) выполняется **явно** (`context.router.replaceAll([const MapRoute()])`), а не делегируется гардам. Гарды служат только защитой.
- **ЗАПРЕЩЕНО:** Ждать, пока изменение `UserBloc` триггернет AutoRoute Guard для перехода на главный экран после авторизации. Это делает UX непредсказуемым. Делай переход явно.

## 3. Эталонный код (Reference Implementation)
```dart
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message), backgroundColor: Colors.red),
                );
              }
              if (state is AuthSuccess) {
                // Обновляем сессию и явно переходим на главный экран
                context.read<UserBloc>().add(Initialize());
                context.router.replaceAll([const MapRoute()]);
              }
            },
          ),
        ],
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return KeyboardDismissArea(
              child: Form(
                key: _formKey,
                child: Column(children: [
                  TextFormField(
                    controller: _emailController,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Введите email' : null,
                  ),
                  if (state is AuthLoading)
                    const CircularProgressIndicator()
                  else
                    FilledButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthBloc>().add(Login(
                            email: _emailController.text.trim(),
                            password: _passwordController.text,
                          ));
                        }
                      },
                      child: const Text('Войти'),
                    ),
                ]),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Закрывает клавиатуру при тапе вне поля ввода.
class KeyboardDismissArea extends StatelessWidget {
  final Widget child;
  const KeyboardDismissArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}
```

## 4. Пример использования (Usage Example)
`SplashScreen` — минимальный экран-заглушка для состояния `UserInitial`:
```dart
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
```

## 5. Инструкция для ИИ (How to apply)
1. Создавай `StatefulWidget` для экранов с формами.
2. Все `TextEditingController` — `final _name = TextEditingController()`, освобождай в `dispose()`.
3. Используй `MultiBlocListener` если экран слушает >1 BLoC.
4. При успехе формы делай навигацию **явно** (`context.router.replaceAll(...)`) после того, как пнешь глобальный BLoC.
5. `KeyboardDismissArea` оборачивает тело экрана с формой.
