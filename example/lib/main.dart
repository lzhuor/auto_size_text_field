import 'package:auto_size_text_field/auto_size_text_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Size TextField Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(title: 'Auto Size TextField Demo'),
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
  static const _presets = <String, String>{
    'short': 'Hello',
    'medium': 'Hello, auto size!',
    'long': 'The quick brown fox jumps over the lazy dog again and again',
  };

  static const _fieldDecoration = InputDecoration(
    border: OutlineInputBorder(),
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  static const _sectionIds = <String>[
    'fixed-width',
    'auto-width',
    'min-width',
    'affixes',
    'multiline',
    'preset-sizes',
    'step-granularity',
    'no-wrap',
    'overflow',
    'form',
  ];

  late final Map<String, TextEditingController> _controllers;
  final _formKey = GlobalKey<FormState>();
  String _preset = 'short';
  String? _formMessage;

  TextEditingController _controller(String id) => _controllers[id]!;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final id in _sectionIds)
        id: TextEditingController(
          text: id == 'min-width' ? '' : _presets[_preset],
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _applyPreset(String preset) {
    setState(() {
      _preset = preset;
      _formMessage = null;
      for (final controller in _controllers.values) {
        controller.text = _presets[preset]!;
      }
    });
  }

  void _clearAll() {
    setState(() {
      _preset = '';
      _formMessage = null;
      for (final controller in _controllers.values) {
        controller.clear();
      }
    });
  }

  void _validateAndSave() {
    final form = _formKey.currentState!;
    if (form.validate()) {
      form.save();
    } else {
      setState(() => _formMessage = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            key: const Key('clear-all'),
            icon: const Icon(Icons.delete),
            tooltip: 'Clear all',
            onPressed: _clearAll,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'All fields need bounded parent constraints to auto-size. '
              'Switch the sample text to compare how each option reacts.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Sample text:'),
                for (final entry in _presets.entries)
                  ChoiceChip(
                    key: Key('preset-${entry.key}'),
                    label: Text(_label(entry.key)),
                    selected: _preset == entry.key,
                    onSelected: (_) => _applyPreset(entry.key),
                  ),
              ],
            ),
            const _SectionHeader('AutoSizeTextField'),
            _DemoCard(
              id: 'fixed-width',
              title: 'Fixed width (fullwidth: true)',
              description: 'Fills the parent width; shrinks from 64 to 24.',
              child: AutoSizeTextField(
                textFieldKey: const Key('field-fixed-width'),
                controller: _controller('fixed-width'),
                minFontSize: 24,
                style: const TextStyle(fontSize: 64),
                decoration: _fieldDecoration,
              ),
            ),
            _DemoCard(
              id: 'auto-width',
              title: 'Auto width (fullwidth: false)',
              description: 'Width follows the measured text, centered.',
              child: Center(
                child: AutoSizeTextField(
                  textFieldKey: const Key('field-auto-width'),
                  controller: _controller('auto-width'),
                  fullwidth: false,
                  textAlign: TextAlign.center,
                  minFontSize: 24,
                  style: const TextStyle(fontSize: 64),
                  decoration: _fieldDecoration,
                ),
              ),
            ),
            _DemoCard(
              id: 'min-width',
              title: 'Hint text & minWidth',
              description: 'Never narrower than 240 even when empty.',
              child: Center(
                child: AutoSizeTextField(
                  textFieldKey: const Key('field-min-width'),
                  controller: _controller('min-width'),
                  fullwidth: false,
                  minWidth: 240,
                  textAlign: TextAlign.center,
                  minFontSize: 24,
                  style: const TextStyle(fontSize: 64),
                  decoration: _fieldDecoration.copyWith(hintText: 'Hint Text'),
                ),
              ),
            ),
            _DemoCard(
              id: 'affixes',
              title: 'Prefix & suffix text',
              description: 'Prefix and suffix are included in the measurement.',
              child: Center(
                child: AutoSizeTextField(
                  textFieldKey: const Key('field-affixes'),
                  controller: _controller('affixes'),
                  fullwidth: false,
                  minWidth: 120,
                  textAlign: TextAlign.center,
                  minFontSize: 24,
                  style: const TextStyle(fontSize: 64),
                  decoration: _fieldDecoration.copyWith(
                    prefixText: '\$',
                    suffixText: '😁',
                  ),
                ),
              ),
            ),
            _DemoCard(
              id: 'multiline',
              title: 'Multiline with padding (maxLines: null)',
              description: 'Wraps and shrinks inside a fixed 180pt height.',
              child: SizedBox(
                height: 180,
                width: double.infinity,
                child: AutoSizeTextField(
                  textFieldKey: const Key('field-multiline'),
                  controller: _controller('multiline'),
                  fullwidth: true,
                  minFontSize: 0,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  textAlignVertical: TextAlignVertical.center,
                  style: const TextStyle(fontSize: 50),
                  decoration: _fieldDecoration.copyWith(
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
            _DemoCard(
              id: 'preset-sizes',
              title: 'Preset font sizes',
              description: 'Only 48, 32, 24 or 16 are used.',
              child: AutoSizeTextField(
                textFieldKey: const Key('field-preset-sizes'),
                controller: _controller('preset-sizes'),
                presetFontSizes: const [48, 32, 24, 16],
                style: const TextStyle(fontSize: 48),
                decoration: _fieldDecoration,
              ),
            ),
            _DemoCard(
              id: 'step-granularity',
              title: 'Step granularity (8)',
              description: 'Font size changes in 8pt steps from 16 to 48.',
              child: AutoSizeTextField(
                textFieldKey: const Key('field-step-granularity'),
                controller: _controller('step-granularity'),
                minFontSize: 16,
                maxFontSize: 48,
                stepGranularity: 8,
                style: const TextStyle(fontSize: 48),
                decoration: _fieldDecoration,
              ),
            ),
            _DemoCard(
              id: 'no-wrap',
              title: 'No word wrap (wrapWords: false)',
              description: 'Shrinks the font to keep the whole line intact.',
              child: AutoSizeTextField(
                textFieldKey: const Key('field-no-wrap'),
                controller: _controller('no-wrap'),
                wrapWords: false,
                minFontSize: 12,
                style: const TextStyle(fontSize: 40),
                decoration: _fieldDecoration,
              ),
            ),
            _DemoCard(
              id: 'overflow',
              title: 'Overflow replacement',
              description: 'Falls back when 20pt still cannot fit in 180pt.',
              child: SizedBox(
                width: 180,
                child: AutoSizeTextField(
                  textFieldKey: const Key('field-overflow'),
                  controller: _controller('overflow'),
                  minFontSize: 20,
                  style: const TextStyle(fontSize: 40),
                  overflowReplacement: const DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.fromBorderSide(
                        BorderSide(color: Colors.amber),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Text too long to fit'),
                    ),
                  ),
                  decoration: _fieldDecoration,
                ),
              ),
            ),
            const _SectionHeader('AutoSizeTextFormField'),
            _DemoCard(
              id: 'form',
              title: 'Form field with validation',
              description: 'Requires at least 3 characters before saving.',
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    AutoSizeTextFormField(
                      textFieldKey: const Key('field-form'),
                      controller: _controller('form'),
                      minFontSize: 18,
                      style: const TextStyle(fontSize: 40),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: _fieldDecoration.copyWith(
                        hintText: 'At least 3 characters',
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Please enter text';
                        if (text.length < 3) return 'Too short';
                        return null;
                      },
                      onSaved: (value) {
                        setState(() => _formMessage = 'Saved: $value');
                      },
                    ),
                    if (_formMessage != null)
                      Text(
                        _formMessage!,
                        key: const Key('form-message'),
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton(
                        key: const Key('validate-form'),
                        onPressed: _validateAndSave,
                        child: const Text('Validate & Save'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _label(String preset) =>
      preset.isEmpty ? preset : preset[0].toUpperCase() + preset.substring(1);
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.id,
    required this.title,
    required this.description,
    required this.child,
  });

  final String id;
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      key: Key('demo-$id'),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            Text(description, style: theme.textTheme.bodySmall),
            child,
          ],
        ),
      ),
    );
  }
}
