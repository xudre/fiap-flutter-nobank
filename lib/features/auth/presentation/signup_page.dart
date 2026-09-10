import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/nobank_form_field.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../theme/nobank_tokens.dart';
import '../../../utils/input_formatters.dart';
import '../../../utils/validators.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cpfController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  int _step = 0;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _nameController.dispose();
    _cpfController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_step == 0 && _profileFormKey.currentState!.validate()) {
      setState(() => _step = 1);
      return;
    }
    if (_step == 1 && _passwordFormKey.currentState!.validate()) {
      setState(() => _step = 2);
    }
  }

  void _goBack() {
    if (_step == 0) {
      context.goNamed(AppRoutes.login);
    } else {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NoBankPageFrame(
        child: SafeArea(
          child: Column(
            children: [
              _SignupAppBar(
                title: _step == 0 ? 'Criar conta' : 'Criar senha',
                onBack: _goBack,
              ),
              const Divider(height: 1),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: switch (_step) {
                    0 => _ProfileStep(
                      key: const ValueKey('profile-step'),
                      formKey: _profileFormKey,
                      nameController: _nameController,
                      cpfController: _cpfController,
                      emailController: _emailController,
                      phoneController: _phoneController,
                      onContinue: _continue,
                    ),
                    1 => _PasswordStep(
                      key: const ValueKey('password-step'),
                      formKey: _passwordFormKey,
                      passwordController: _passwordController,
                      confirmationController: _confirmationController,
                      obscurePassword: _obscurePassword,
                      obscureConfirmation: _obscureConfirmation,
                      onTogglePassword: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      onToggleConfirmation: () => setState(
                        () => _obscureConfirmation = !_obscureConfirmation,
                      ),
                      onContinue: _continue,
                    ),
                    _ => _AccountCreatedStep(
                      key: const ValueKey('created-step'),
                      onLogin: () => context.goNamed(AppRoutes.login),
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignupAppBar extends StatelessWidget {
  const _SignupAppBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            IconButton(
              onPressed: onBack,
              tooltip: 'Voltar',
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const Spacer(),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}

class _ProfileStep extends StatelessWidget {
  const _ProfileStep({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.cpfController,
    required this.emailController,
    required this.phoneController,
    required this.onContinue,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController cpfController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ProgressHeader(step: 1),
            const SizedBox(height: 24),
            Text(
              'Vamos começar',
              style: Theme.of(
                context,
              ).textTheme.headlineLarge?.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 4),
            Text(
              'Preencha seus dados para abrir sua conta NoBank.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            NoBankFormField(
              label: 'Nome completo',
              hintText: 'Como aparece no documento',
              controller: nameController,
              prefixIcon: const Icon(Icons.badge_outlined),
              validator: (value) =>
                  Validators.required(value, 'o nome completo'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            NoBankFormField(
              label: 'CPF',
              hintText: '000.000.000-00',
              controller: cpfController,
              keyboardType: TextInputType.number,
              inputFormatters: [CpfInputFormatter()],
              prefixIcon: const Icon(Icons.badge_outlined),
              validator: Validators.cpf,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            NoBankFormField(
              label: 'E-mail',
              hintText: 'nome@exemplo.com',
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.mail_outline_rounded),
              validator: Validators.email,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            NoBankFormField(
              label: 'Celular',
              hintText: '(00) 00000-0000',
              controller: phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [PhoneInputFormatter()],
              prefixIcon: const Icon(Icons.phone_outlined),
              validator: Validators.phone,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onContinue,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Continuar'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 19),
                  ],
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () => context.goNamed(AppRoutes.login),
                child: const Text('Já tem uma conta? Entrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordStep extends StatelessWidget {
  const _PasswordStep({
    super.key,
    required this.formKey,
    required this.passwordController,
    required this.confirmationController,
    required this.obscurePassword,
    required this.obscureConfirmation,
    required this.onTogglePassword,
    required this.onToggleConfirmation,
    required this.onContinue,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController passwordController;
  final TextEditingController confirmationController;
  final bool obscurePassword;
  final bool obscureConfirmation;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmation;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ProgressHeader(step: 2),
            const SizedBox(height: 24),
            Text(
              'Proteja sua conta',
              style: Theme.of(
                context,
              ).textTheme.headlineLarge?.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 4),
            Text(
              'Crie uma senha forte e fácil de lembrar.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            NoBankFormField(
              label: 'Senha',
              controller: passwordController,
              obscureText: obscurePassword,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: onTogglePassword,
                tooltip: obscurePassword ? 'Exibir senha' : 'Ocultar senha',
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              validator: Validators.password,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            NoBankFormField(
              label: 'Confirmar senha',
              controller: confirmationController,
              obscureText: obscureConfirmation,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: onToggleConfirmation,
                tooltip: obscureConfirmation ? 'Exibir senha' : 'Ocultar senha',
                icon: Icon(
                  obscureConfirmation
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              validator: (value) {
                final baseError = Validators.password(value);
                if (baseError != null) return baseError;
                return value == passwordController.text
                    ? null
                    : 'As senhas precisam ser iguais.';
              },
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sua senha precisa ter:',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 10),
                  Text('• no mínimo 8 caracteres'),
                  Text('• uma letra maiúscula'),
                  Text('• um número'),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onContinue,
                child: const Text('Criar conta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCreatedStep extends StatelessWidget {
  const _AccountCreatedStep({super.key, required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: const BoxDecoration(
              color: Color(0xFFECFDF5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Color(0xFF059669),
              size: 64,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Conta criada!',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 10),
          Text(
            'Seu cadastro foi concluído com sucesso. Agora você já pode acessar o NoBank.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onLogin,
              child: const Text('Entrar no NoBank'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Sua conta simulada está pronta para os próximos conteúdos.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ETAPA $step DE 2',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: NoBankTokens.primary,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: step / 2,
            minHeight: 4,
            backgroundColor: Theme.of(context).colorScheme.outline,
            color: NoBankTokens.primary,
          ),
        ),
      ],
    );
  }
}
