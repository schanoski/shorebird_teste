import 'package:flutter/material.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

void main() {
  runApp(const MyApp());
}

// Instância global do ShorebirdCodePush
final shorebirdCodePush = ShorebirdCodePush();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const MyHomePage(title: 'Missão dada é missão cumprida'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  bool _isUpdateAvailable = false;
  bool _isCheckingForUpdate = false;
  int? _currentPatchNumber;
  String _updateStatus = 'Verificando...';

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _checkForUpdates();
      }
    });
  }

  Future<void> _checkForUpdates() async {
    print('��� Iniciando verificação de atualizações...');
    
    setState(() {
      _isCheckingForUpdate = true;
      _updateStatus = 'Verificando atualizações...';
    });

    try {
      print('��� Verificando disponibilidade de nova atualização...');
      final isAvailable = await shorebirdCodePush.isNewPatchAvailableForDownload();
      print('��� Nova atualização disponível: $isAvailable');
      
      print('��� Lendo patch atual...');
      final currentPatchNumber = await shorebirdCodePush.currentPatchNumber();
      print('��� Patch atual: $currentPatchNumber');
      
      setState(() {
        _isUpdateAvailable = isAvailable;
        _currentPatchNumber = currentPatchNumber;
        _isCheckingForUpdate = false;
        
        if (isAvailable) {
          _updateStatus = 'Atualização disponível! Patch atual: ${currentPatchNumber ?? 'N/A'}';
        } else {
          _updateStatus = 'App está atualizado. Patch: ${currentPatchNumber ?? 'N/A'}';
        }
      });

      print('��� Shorebird Status:');
      print('  ├─ Nova atualização disponível: $isAvailable');
      print('  └─ Patch atual: $currentPatchNumber');
      
      if (isAvailable) {
        print('��� Iniciando download da atualização...');
        setState(() {
          _updateStatus = 'Baixando atualização...';
        });
        
        await shorebirdCodePush.downloadUpdateIfAvailable();
        
        final newPatchNumber = await shorebirdCodePush.currentPatchNumber();
        
        setState(() {
          _updateStatus = 'Atualização baixada! Patch $newPatchNumber. REINICIE O APP.';
          _isUpdateAvailable = false;
          _currentPatchNumber = newPatchNumber;
        });
        print('✅ Atualização baixada com sucesso!');
        print('⚠️  AÇÃO NECESSÁRIA: REINICIE O APP COMPLETAMENTE!');
      }
    } catch (e, stackTrace) {
      setState(() {
        _isCheckingForUpdate = false;
        _updateStatus = 'Erro: $e';
      });
      print('❌ ERRO ao verificar atualizações:');
      print('   Mensagem: $e');
      print('   Stack trace: $stackTrace');
    }
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('Missão dada é missão cumprida:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: _isUpdateAvailable ? Colors.orange.shade100 : Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isUpdateAvailable ? Colors.orange : Colors.green,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _isUpdateAvailable ? Icons.update : Icons.check_circle,
                    color: _isUpdateAvailable ? Colors.orange : Colors.green,
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _updateStatus,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _isUpdateAvailable ? Colors.orange.shade900 : Colors.green.shade900,
                    ),
                  ),
                  if (_currentPatchNumber != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Patch Atual: $_currentPatchNumber',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                  if (_updateStatus.contains('REINICIE')) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red, width: 2),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.restart_alt, color: Colors.red.shade700, size: 30),
                          const SizedBox(height: 4),
                          Text(
                            '⚠️ FECHE E REABRA O APP',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade900,
                            ),
                          ),
                          Text(
                            'Para aplicar a atualização',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isCheckingForUpdate ? null : _checkForUpdates,
                    icon: _isCheckingForUpdate
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(_isCheckingForUpdate ? 'Verificando...' : 'Verificar Novamente'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}
