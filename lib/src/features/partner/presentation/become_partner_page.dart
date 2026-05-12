import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class BecomePartnerPage extends StatefulWidget {
  const BecomePartnerPage({super.key, required this.scope});

  final AppScope scope;

  @override
  State<BecomePartnerPage> createState() => _BecomePartnerPageState();
}

class _BecomePartnerPageState extends State<BecomePartnerPage> {
  late final TextEditingController _binController;
  late final TextEditingController _companyNameController;
  late final TextEditingController _cityController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _regionController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _telegramController = TextEditingController();
  final _instagramController = TextEditingController();
  final _websiteController = TextEditingController();
  final _logoUrlController = TextEditingController();

  PartnerApplication? _application;
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.scope.session.profile;
    _binController = TextEditingController();
    _companyNameController = TextEditingController();
    _cityController = TextEditingController(text: profile?.city ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
    _load();
  }

  @override
  void dispose() {
    _binController.dispose();
    _companyNameController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _regionController.dispose();
    _whatsappController.dispose();
    _telegramController.dispose();
    _instagramController.dispose();
    _websiteController.dispose();
    _logoUrlController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final application = await widget.scope.partnerUseCases.getMyApplication();
      if (!mounted) {
        return;
      }
      setState(() => _application = application);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final application = await widget.scope.partnerUseCases.submitApplication(
        bin: _binController.text,
        companyName: _companyNameController.text,
        city: _cityController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        description: _descriptionController.text,
        address: _addressController.text,
        region: _regionController.text,
        whatsapp: _whatsappController.text,
        telegram: _telegramController.text,
        instagram: _instagramController.text,
        website: _websiteController.text,
        logoUrl: _logoUrlController.text,
      );
      if (!mounted) {
        return;
      }
      setState(() => _application = application);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заявка на партнерство отправлена')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Стать партнером')),
      body: AppGradientBackground(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
                  children: [
                    const SectionTitle(
                      title: 'Партнерский кабинет',
                      subtitle:
                          'Подайте заявку на роль PARTNER, чтобы публиковать услуги и управлять подписками.',
                    ),
                    const SizedBox(height: 16),
                    if (_application != null) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Текущая заявка',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 12),
                              _StatusRow(
                                label: 'Статус',
                                value: _application!.status,
                              ),
                              const SizedBox(height: 8),
                              _StatusRow(
                                label: 'БИН',
                                value: _application!.bin,
                              ),
                              const SizedBox(height: 8),
                              _StatusRow(
                                label: 'Дата подачи',
                                value: formatDateTimeLabel(
                                  _application!.createdAt,
                                ),
                              ),
                              if (_application!.rejectionReason.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  'Причина отклонения',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Text(_application!.rejectionReason),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (_application == null || _application!.isRejected)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              TextField(
                                controller: _binController,
                                decoration: const InputDecoration(
                                  labelText: 'БИН',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _companyNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Название компании',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _cityController,
                                decoration: const InputDecoration(
                                  labelText: 'Город',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _phoneController,
                                decoration: const InputDecoration(
                                  labelText: 'Телефон',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _emailController,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _addressController,
                                decoration: const InputDecoration(
                                  labelText: 'Адрес',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _descriptionController,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Описание',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _regionController,
                                decoration: const InputDecoration(
                                  labelText: 'Регион',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _whatsappController,
                                decoration: const InputDecoration(
                                  labelText: 'WhatsApp',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _telegramController,
                                decoration: const InputDecoration(
                                  labelText: 'Telegram',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _instagramController,
                                decoration: const InputDecoration(
                                  labelText: 'Instagram',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _websiteController,
                                decoration: const InputDecoration(
                                  labelText: 'Website',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _logoUrlController,
                                decoration: const InputDecoration(
                                  labelText: 'Logo URL',
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _submitting ? null : _submit,
                                  child: Text(
                                    _submitting
                                        ? 'Отправляем...'
                                        : 'Отправить заявку',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_application!.isPending)
                      const EmptyStateCard(
                        icon: Icons.hourglass_top_rounded,
                        title: 'Заявка на рассмотрении',
                        message:
                            'Мы проверим данные и откроем партнерский кабинет после одобрения.',
                      )
                    else if (_application!.isApproved)
                      const EmptyStateCard(
                        icon: Icons.verified_rounded,
                        title: 'Заявка одобрена',
                        message:
                            'Партнерская роль уже подтверждена. После обновления сессии кабинет станет доступен.',
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
