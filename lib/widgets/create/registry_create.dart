import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sentinela/core/app_constants.dart';
import 'package:sentinela/core/service_locator.dart';
import 'package:sentinela/data/models/registry.dart';
import 'package:sentinela/data/models/unit.dart';
import 'package:sentinela/pages/plate_scanner_page.dart';
import 'package:sentinela/widgets/create/plate_input_field.dart';
import 'package:sentinela/widgets/select/unit_selector.dart';
import 'package:sentinela/widgets/title/page_title.dart';
import 'package:sentinela/widgets/title/secondary_title.dart';

class RegistryCreate extends StatefulWidget {
  const RegistryCreate({super.key});

  @override
  State<RegistryCreate> createState() => _RegistryCreateState();
}

class _RegistryCreateState extends State<RegistryCreate> {
  String type = '';
  String licensePlate = '';
  String driver = '';
  String documentNumber = '';
  String unitId = '';
  String notes = '';

  final driverNameController = TextEditingController();
  final driverDocumentController = TextEditingController();
  final licensePlateController = TextEditingController();
  final notesController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  late final Future<List<Unit>> _unitsFuture;

  Future<void> _selectFirstUnit() async {
    final units = await _unitsFuture;
    if (units.isNotEmpty && mounted) {
      setState(() => unitId = units.first.id);
    }
  }

  Future<void> _pickPlateByCamera() async {
    final plate = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const PlateScannerPage()));
    if (plate == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nenhuma placa reconhecida')),
        );
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      licensePlate = plate;
      licensePlateController.text = plate;
    });
    await _fillLastDriver(plate);
  }

  Future<void> _fillLastDriver(String plate) async {
    if (unitId.isEmpty) return;
    final Registry? last = await ServiceLocator.instance.registries.lastDriver(
      plate,
      unitId,
    );
    if (!mounted) return;
    setState(() {
      if (last != null) {
        driver = last.driver;
        documentNumber = last.documentNumber;
        driverNameController.text = last.driver;
        driverDocumentController.text = last.documentNumber;
      } else {
        driver = '';
        documentNumber = '';
        driverNameController.text = '';
        driverDocumentController.text = '';
      }
    });
  }

  Future<void> _submit() async {
    if (unitId.isEmpty) {
      _showSnack('Selecione a unidade');
      return;
    }
    if (type.isEmpty) {
      _showSnack('Selecione o tipo de movimentação');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final authorId = ServiceLocator.instance.auth.currentUserId ?? '';
    final result = await ServiceLocator.instance.registries.setRegistry(
      type: type,
      licensePlate: licensePlate,
      driver: driver,
      documentNumber: documentNumber,
      unitId: unitId,
      notes: notes,
      authorId: authorId,
    );
    if (!mounted) return;
    result.when(
      success: (_) {
        _showSnack('Registro Criado');
        FocusManager.instance.primaryFocus?.unfocus();
        setState(() {
          type = '';
          licensePlate = '';
          driver = '';
          documentNumber = '';
          unitId = '';
          notes = '';
          driverNameController.text = '';
          driverDocumentController.text = '';
          licensePlateController.text = '';
          notesController.text = '';
        });
      },
      failure: (error) => _showSnack(error.message),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    _unitsFuture = ServiceLocator.instance.units.getActiveUnits();
    _selectFirstUnit();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          const PageTitle(title: 'Registro'),
          const SecondaryTitle(title: 'Tipo de Movimentação'),
          Row(
            children: [
              Expanded(child: _buildTypeButton(MovementType.entrada)),
              const SizedBox(width: 10),
              Expanded(child: _buildTypeButton(MovementType.saida)),
            ],
          ),
          const SecondaryTitle(title: 'Unidades'),
          FutureBuilder<List<Unit>>(
            future: _unitsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              final units = snapshot.data ?? [];
              if (units.isEmpty) return const SizedBox();
              return UnitSelector(
                units: units,
                selectedUnitId: unitId,
                onSelected: (id) => setState(() => unitId = id),
              );
            },
          ),
          const SizedBox(height: 16),
          const SecondaryTitle(title: 'Placa'),
          PlateInputField(
            controller: licensePlateController,
            showCameraButton: !kIsWeb,
            onCameraTap: _pickPlateByCamera,
            helperText:
                'Caso o veículo já tenha se movimentado na sua unidade os dados do último condutor serão automaticamente preenchidos',
            onChanged: (value) {
              setState(() => licensePlate = value);
              if (value.length > 4) {
                _fillLastDriver(value);
              }
            },
            validator: (value) => value == null || value.length < 7
                ? 'Digite a placa completa'
                : null,
          ),
          const SizedBox(height: 16),
          const SecondaryTitle(title: 'Dados do Condutor'),
          TextFormField(
            controller: driverNameController,
            decoration: const InputDecoration(
              labelText: 'Nome',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => driver = value),
            validator: (value) =>
                value == null || value.isEmpty ? 'Campo Obrigatório' : null,
          ),
          TextFormField(
            controller: driverDocumentController,
            decoration: const InputDecoration(
              labelText: 'Documento',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => documentNumber = value),
          ),
          TextFormField(
            controller: notesController,
            decoration: const InputDecoration(
              labelText: 'Observações',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => notes = value),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Enviar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(String value) {
    final selected = type == value;
    return GestureDetector(
      onTap: () => setState(() => type = value),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface,
            width: selected ? 2 : 1,
          ),
          borderRadius: const BorderRadius.all(Radius.circular(6)),
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
        ),
        padding: const EdgeInsets.all(10),
        child: Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
