import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../data/demo_repositorio.dart';
import '../sessao.dart';
import 'comum.dart';

class LoginTela extends StatefulWidget {
  const LoginTela({super.key});
  @override
  State<LoginTela> createState() => _LoginTelaState();
}

class _LoginTelaState extends State<LoginTela> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _entrando = false;

  Future<void> _entrar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _entrando = true);
    try {
      await context.read<Sessao>().entrar(_email.text, _senha.text);
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

  void _preencher(String email) {
    _email.text = email;
    _senha.text = DemoRepositorio.senha;
    _entrar();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Icon(Icons.child_care, size: 72, color: cs.primary),
                  const SizedBox(height: 8),
                  Text('CMEI Conecta',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                  Text('A agenda da creche no celular da família',
                      textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 32),
                  TextFormField(
                    key: const Key('email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    validator: obrigatorio,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('senha'),
                    controller: _senha,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Senha'),
                    validator: obrigatorio,
                    onFieldSubmitted: (_) => _entrar(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const Key('entrar'),
                    onPressed: _entrando ? null : _entrar,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(_entrando ? 'Entrando…' : 'Entrar'),
                    ),
                  ),
                  if (Config.demo) ...[
                    const SizedBox(height: 32),
                    Card(
                      color: cs.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Modo demonstração', style: Theme.of(context).textTheme.titleMedium),
                          const Text('Dados fictícios, guardados só nesta tela. Escolha um perfil:'),
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            ActionChip(
                                avatar: const Icon(Icons.family_restroom, size: 18),
                                label: const Text('Responsável'),
                                onPressed: () => _preencher('carla@exemplo.org')),
                            ActionChip(
                                avatar: const Icon(Icons.school, size: 18),
                                label: const Text('Educadora'),
                                onPressed: () => _preencher('helena@exemplo.org')),
                            ActionChip(
                                avatar: const Icon(Icons.admin_panel_settings, size: 18),
                                label: const Text('Direção'),
                                onPressed: () => _preencher('direcao@exemplo.org')),
                          ]),
                        ]),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
