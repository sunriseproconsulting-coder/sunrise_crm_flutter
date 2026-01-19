import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/cold_calling.dart';
import '../bloc/cold_calling_bloc.dart';
import '../bloc/cold_calling_event.dart';
import '../bloc/cold_calling_state.dart';

class CreateColdCallingPage extends StatefulWidget {
  const CreateColdCallingPage({super.key});

  @override
  State<CreateColdCallingPage> createState() => _CreateColdCallingPageState();
}

class _CreateColdCallingPageState extends State<CreateColdCallingPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _flatNumberController = TextEditingController();

  int? _selectedSocietyId;
  List<Society> _societies = [];

  @override
  void initState() {
    super.initState();
    context.read<ColdCallingBloc>().add(const LoadSocieties());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _flatNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Cold Calling Data'),
      ),
      body: BlocConsumer<ColdCallingBloc, ColdCallingState>(
        listener: (context, state) {
          if (state is SocietiesLoaded) {
            setState(() => _societies = state.societies);
          }
          if (state is ColdCallingDataCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Record created successfully'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          }
          if (state is ColdCallingDataCreateError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is ColdCallingDataCreating;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Contact Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Contact Information',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.phone),
                          ),
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter phone number';
                            }
                            if (value.length < 10) {
                              return 'Please enter valid phone number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Location Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Location Information',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<int>(
                          value: _selectedSocietyId,
                          decoration: const InputDecoration(
                            labelText: 'Society (optional)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.apartment),
                          ),
                          items: [
                            const DropdownMenuItem<int>(
                              value: null,
                              child: Text('No Society'),
                            ),
                            ..._societies.map((society) {
                              return DropdownMenuItem<int>(
                                value: society.id,
                                child: Text(society.name),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() => _selectedSocietyId = value);
                          },
                        ),
                        if (_selectedSocietyId != null) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _flatNumberController,
                            decoration: const InputDecoration(
                              labelText: 'Flat Number',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.home),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Address',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.location_on),
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Submit
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submitForm,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create Record'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<ColdCallingBloc>().add(
          CreateColdCallingDataEvent(
            name: _nameController.text,
            phone: _phoneController.text,
            email: _emailController.text.isNotEmpty
                ? _emailController.text
                : null,
            address: _addressController.text.isNotEmpty
                ? _addressController.text
                : null,
            societyId: _selectedSocietyId,
            flatNumber: _flatNumberController.text.isNotEmpty
                ? _flatNumberController.text
                : null,
          ),
        );
  }
}
