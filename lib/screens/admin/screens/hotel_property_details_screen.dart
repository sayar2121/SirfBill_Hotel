import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../widgets/app_toast.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart'
    hide AppCardHeader, AppCardSection; // Avoid conflicts if any
import '../models/hotel_property_model.dart';
import '../services/hotel_property_service.dart';

class HotelPropertyDetailsScreen extends ConsumerStatefulWidget {
  const HotelPropertyDetailsScreen({super.key});

  @override
  ConsumerState<HotelPropertyDetailsScreen> createState() => _HotelPropertyDetailsScreenState();
}

class _HotelPropertyDetailsScreenState extends ConsumerState<HotelPropertyDetailsScreen> {
  List<HotelPropertySummary> _properties = [];
  HotelPropertyDetails? _selectedProperty;
  bool _isLoadingProperties = true;
  bool _isLoadingDetails = false;
  bool _isSaving = false;
  bool _isEditing = false;
  String? _error;
  String? _adminLoginId;

  // Form controllers
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _checkInCtrl = TextEditingController();
  final _checkOutCtrl = TextEditingController();
  final _cformConfigCtrl = TextEditingController();
  final _taxConfigCtrl = TextEditingController();
  final _cancellationPolicyCtrl = TextEditingController();
  bool _isActive = true;

  // Focus nodes for time pickers
  final _checkInFocus = FocusNode();
  final _checkOutFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _gstinCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _checkInCtrl.dispose();
    _checkOutCtrl.dispose();
    _cformConfigCtrl.dispose();
    _taxConfigCtrl.dispose();
    _cancellationPolicyCtrl.dispose();
    _checkInFocus.dispose();
    _checkOutFocus.dispose();
    super.dispose();
  }

  Future<void> _loadProperties() async {
    setState(() {
      _isLoadingProperties = true;
      _error = null;
    });
    try {
      final list = await HotelPropertyService.fetchProperties();
      if (!mounted) return;
      setState(() {
        _properties = list;
        _isLoadingProperties = false;
      });
      if (list.isNotEmpty) {
        await _loadPropertyDetails(list.first.id);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingProperties = false;
        _error = HotelPropertyService.extractErrorMessage(e);
      });
    }
  }

  Future<void> _loadPropertyDetails(String propertyId) async {
    setState(() {
      _isLoadingDetails = true;
      _selectedProperty = null;
      _error = null;
    });
    try {
      final details = await HotelPropertyService.fetchFullDetails(
        propertyId: propertyId,
      );
      if (!mounted) return;
      if (details == null) {
        setState(() {
          _isLoadingDetails = false;
          _error = 'Property not found. Please select another property.';
        });
        return;
      }
      setState(() {
        _selectedProperty = details;
        _adminLoginId = details.adminLoginId;
        _isLoadingDetails = false;
      });
      _populateForm(details);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetails = false;
        _error = HotelPropertyService.extractErrorMessage(e);
      });
    }
  }

  void _populateForm(HotelPropertyDetails p) {
    _nameCtrl.text = p.name;
    _codeCtrl.text = p.code;
    _addressCtrl.text = p.address;
    _cityCtrl.text = p.city;
    _stateCtrl.text = p.state;
    _gstinCtrl.text = p.gstin;
    _phoneCtrl.text = p.phone;
    _emailCtrl.text = p.email;
    _checkInCtrl.text = p.checkInTime;
    _checkOutCtrl.text = p.checkOutTime;
    _cformConfigCtrl.text = const JsonEncoder.withIndent('  ').convert(p.cformConfig);
    _taxConfigCtrl.text = const JsonEncoder.withIndent('  ').convert(p.taxConfig);
    _cancellationPolicyCtrl.text = const JsonEncoder.withIndent('  ').convert(p.cancellationPolicy);
    _isActive = p.isActive;
  }

  Map<String, dynamic> _getChangedFields() {
    if (_selectedProperty == null) return {};
    final changes = <String, dynamic>{};

    void checkAndAdd(String key, dynamic currentValue, dynamic newValue) {
      if (currentValue != newValue) {
        changes[key] = newValue;
      }
    }

    checkAndAdd('name', _selectedProperty!.name, _nameCtrl.text.trim());
    checkAndAdd('code', _selectedProperty!.code, _codeCtrl.text.trim());
    checkAndAdd('address', _selectedProperty!.address, _addressCtrl.text.trim());
    checkAndAdd('city', _selectedProperty!.city, _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim());
    checkAndAdd('state', _selectedProperty!.state, _stateCtrl.text.trim().isEmpty ? null : _stateCtrl.text.trim());
    checkAndAdd('gstin', _selectedProperty!.gstin, _gstinCtrl.text.trim().isEmpty ? null : _gstinCtrl.text.trim());
    checkAndAdd('phone', _selectedProperty!.phone, _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim());
    checkAndAdd('email', _selectedProperty!.email, _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim());
    checkAndAdd('check_in_time', _selectedProperty!.checkInTime, _checkInCtrl.text.trim());
    checkAndAdd('check_out_time', _selectedProperty!.checkOutTime, _checkOutCtrl.text.trim());

    try {
      final cform = _cformConfigCtrl.text.trim().isEmpty
          ? <String, dynamic>{}
          : (jsonDecode(_cformConfigCtrl.text.trim()) as Map<String, dynamic>);
      if (_mapEquals(cform, _selectedProperty!.cformConfig) == false) {
        changes['cform_config'] = cform;
      }
    } catch (_) {}

    try {
      final tax = _taxConfigCtrl.text.trim().isEmpty
          ? <String, dynamic>{}
          : (jsonDecode(_taxConfigCtrl.text.trim()) as Map<String, dynamic>);
      if (_mapEquals(tax, _selectedProperty!.taxConfig) == false) {
        changes['tax_config'] = tax;
      }
    } catch (_) {}

    try {
      final cancel = _cancellationPolicyCtrl.text.trim().isEmpty
          ? <String, dynamic>{}
          : (jsonDecode(_cancellationPolicyCtrl.text.trim()) as Map<String, dynamic>);
      if (_mapEquals(cancel, _selectedProperty!.cancellationPolicy) == false) {
        changes['cancellation_policy'] = cancel;
      }
    } catch (_) {}

    if (_selectedProperty!.isActive != _isActive) {
      changes['is_active'] = _isActive;
    }

    return changes;
  }

  bool _mapEquals(Map<String, dynamic> a, Map<String, dynamic> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key)) return false;
      if (a[key] != b[key]) return false;
    }
    return true;
  }

  void _showToast(String message, {AppNotificationType type = AppNotificationType.info, Duration duration = const Duration(seconds: 3)}) {
    if (!mounted) return;
    AppToast.show(context, message, type: type, duration: duration);
  }

  Future<void> _saveChanges() async {
    if (_selectedProperty == null) return;
    final changes = _getChangedFields();
    if (changes.isEmpty) {
      _showToast('No changes to save.', type: AppNotificationType.info);
      return;
    }

    // Client-side validation
    final gstin = _gstinCtrl.text.trim();
    if (gstin.isNotEmpty && gstin.length > 20) {
      _showToast('GSTIN must be at most 20 characters.', type: AppNotificationType.error);
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      _showToast('Property name is required.', type: AppNotificationType.error);
      return;
    }
    if (_addressCtrl.text.trim().isEmpty) {
      _showToast('Property address is required.', type: AppNotificationType.error);
      return;
    }

    // Validate time format HH:mm
    final timeRegex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');
    if (!timeRegex.hasMatch(_checkInCtrl.text.trim())) {
      _showToast('Check-in time must be in HH:mm format (24-hour).', type: AppNotificationType.error);
      return;
    }
    if (!timeRegex.hasMatch(_checkOutCtrl.text.trim())) {
      _showToast('Check-out time must be in HH:mm format (24-hour).', type: AppNotificationType.error);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final warning = await HotelPropertyService.updateProperty(
        propertyId: _selectedProperty!.id,
        changedFields: changes,
      );
      if (!mounted) return;
      if (warning != null) {
        _showToast(warning, type: AppNotificationType.warning, duration: const Duration(seconds: 6));
      } else {
        // Refresh details after successful update
        await _loadPropertyDetails(_selectedProperty!.id);
        setState(() => _isEditing = false);
        _showToast('Property details updated successfully.', type: AppNotificationType.success);
      }
    } catch (e) {
      if (!mounted) return;
      _showToast(HotelPropertyService.extractErrorMessage(e), type: AppNotificationType.error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickTime(TextEditingController controller, FocusNode focusNode) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      controller.text = picked.format(context); // HH:mm format
      focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    if (_isLoadingProperties) {
      return _LoadingScreen(cardBg: cardBg, borderColor: borderColor);
    }

    if (_error != null && _properties.isEmpty) {
      return _ErrorScreen(
        error: _error!,
        onRetry: _loadProperties,
        cardBg: cardBg,
        borderColor: borderColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.apartment_rounded, size: 22, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Property Details & Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('View and edit property information', style: TextStyle(fontSize: 12, color: textSecondary)),
                    ],
                  ),
                ],
              ),
              if (_selectedProperty != null && !_isLoadingDetails) ...[
                if (!_isEditing) ...[
                  AppButton(
                    type: ButtonType.outline,
                    onPressed: () => setState(() => _isEditing = true),
                    label: 'Edit Details',
                    icon: Icons.edit_outlined,
                  ),
                ] else ...[
                  const SizedBox(width: 8),
                  AppButton(
                    type: ButtonType.outline,
                    onPressed: () {
                      _populateForm(_selectedProperty!);
                      setState(() => _isEditing = false);
                    },
                    label: 'Cancel',
                    icon: Icons.close_rounded,
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    type: ButtonType.primary,
                    onPressed: _isSaving ? null : _saveChanges,
                    label: _isSaving ? 'Saving…' : 'Save Changes',
                    icon: _isSaving ? Icons.hourglass_empty_rounded : Icons.save_outlined,
                    isLoading: _isSaving,
                  ),
                ],
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Property Selector + Basic Info
          if (_properties.isNotEmpty) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedProperty?.id,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Select Property',
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: inputBg,
                          ),
                          items: _properties.map((p) {
                            return DropdownMenuItem<String>(
                              value: p.id,
                              child: Text(p.name, overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null && val != _selectedProperty?.id) {
                              _loadPropertyDetails(val);
                            }
                          },
                        ),
                      ),
                      if (_selectedProperty != null) ...[
                        const SizedBox(width: 12),
                        _PropertyStatusChip(isActive: _selectedProperty!.isActive),
                      ],
                    ],
                  ),
                  if (_selectedProperty != null && !_isLoadingDetails) ...[
                    const SizedBox(height: 16),
                    _PropertyBasicInfo(property: _selectedProperty!, textSecondary: textSecondary),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Full Details / Edit Form
          if (_selectedProperty != null && !_isLoadingDetails) ...[
            if (_isEditing)
              _EditPropertyForm(
                nameCtrl: _nameCtrl,
                codeCtrl: _codeCtrl,
                addressCtrl: _addressCtrl,
                cityCtrl: _cityCtrl,
                stateCtrl: _stateCtrl,
                gstinCtrl: _gstinCtrl,
                phoneCtrl: _phoneCtrl,
                emailCtrl: _emailCtrl,
                checkInCtrl: _checkInCtrl,
                checkOutCtrl: _checkOutCtrl,
                cformConfigCtrl: _cformConfigCtrl,
                taxConfigCtrl: _taxConfigCtrl,
                cancellationPolicyCtrl: _cancellationPolicyCtrl,
                isActive: _isActive,
                onActiveChanged: (v) => setState(() => _isActive = v),
                onPickCheckIn: () => _pickTime(_checkInCtrl, _checkInFocus),
                onPickCheckOut: () => _pickTime(_checkOutCtrl, _checkOutFocus),
                isSaving: _isSaving,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                inputBg: inputBg,
                borderColor: borderColor,
              )
            else
              _PropertyDetailsView(
                property: _selectedProperty!,
                adminLoginId: _adminLoginId,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                cardBg: cardBg,
                borderColor: borderColor,
              ),
          ] else if (_isLoadingDetails) ...[
            _LoadingDetails(cardBg: cardBg, borderColor: borderColor),
          ] else if (_error != null) ...[
            _ErrorScreen(
              error: _error!,
              onRetry: () {
                if (_properties.isNotEmpty) {
                  _loadPropertyDetails(_properties.first.id);
                }
              },
              cardBg: cardBg,
              borderColor: borderColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

// ===== Sub-widgets =====

class _LoadingScreen extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  const _LoadingScreen({required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading properties…', style: TextStyle(color: Color(0xFF64748B))),
        ]),
      ),
    );
  }
}

class _LoadingDetails extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  const _LoadingDetails({required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: const Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading property details…', style: TextStyle(color: Color(0xFF64748B))),
        ]),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  const _ErrorScreen({
    required this.error,
    required this.onRetry,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFEF4444)),
          const SizedBox(height: 12),
          Text('Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary)),
          const SizedBox(height: 8),
          Text(error, style: TextStyle(color: textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppButton(
            type: ButtonType.primary,
            onPressed: onRetry,
            label: 'Retry',
            icon: Icons.refresh_rounded,
          ),
        ]),
      ),
    );
  }
}

class _PropertyStatusChip extends StatelessWidget {
  final bool isActive;
  const _PropertyStatusChip({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isActive ? const Color(0xFF16A34A) : const Color(0xFFEF4444)).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: isActive ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
        ),
      ),
    );
  }
}

class _PropertyBasicInfo extends StatelessWidget {
  final HotelPropertyDetails property;
  final Color textSecondary;
  const _PropertyBasicInfo({required this.property, required this.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      children: [
        if (property.code.isNotEmpty) _InfoChip(label: 'Code', value: property.code, textSecondary: textSecondary),
        if (property.adminLoginId != null) _InfoChip(label: 'Admin Login', value: property.adminLoginId!, textSecondary: textSecondary),
        _InfoChip(label: 'Buildings', value: property.buildingsCount.toString(), textSecondary: textSecondary),
        _InfoChip(label: 'Rooms', value: property.roomsCount.toString(), textSecondary: textSecondary),
        if (property.createdAt != null)
          _InfoChip(label: 'Created', value: _formatDate(property.createdAt!), textSecondary: textSecondary),
      ],
    );
  }

  String _formatDate(String iso) {
    try {
      return DateFormat('MMM d, yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color textSecondary;
  const _InfoChip({required this.label, required this.value, required this.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ', style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.w600)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _PropertyDetailsView extends StatelessWidget {
  final HotelPropertyDetails property;
  final String? adminLoginId;
  final Color textPrimary;
  final Color textSecondary;
  final Color cardBg;
  final Color borderColor;

  const _PropertyDetailsView({
    required this.property,
    this.adminLoginId,
    required this.textPrimary,
    required this.textSecondary,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Read-only fields grouped in cards
        _DetailCard(
          title: 'Basic Information',
          icon: Icons.info_outline_rounded,
          fields: [
            _DetailRow(label: 'Property ID', value: property.id, monospace: true),
            _DetailRow(label: 'Tenant ID', value: property.tenantId, monospace: true),
            _DetailRow(label: 'Name', value: property.name),
            _DetailRow(label: 'Code', value: property.code.isEmpty ? '—' : property.code),
            _DetailRow(label: 'Address', value: property.address),
            _DetailRow(label: 'City', value: property.city.isEmpty ? '—' : property.city),
            _DetailRow(label: 'State', value: property.state.isEmpty ? '—' : property.state),
            if (property.adminLoginId != null)
              _DetailRow(label: 'Admin Login ID', value: property.adminLoginId!, monospace: true),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Contact & Tax',
          icon: Icons.contact_phone_outlined,
          fields: [
            _DetailRow(label: 'GSTIN', value: property.gstin.isEmpty ? '—' : property.gstin, monospace: true),
            _DetailRow(label: 'Phone', value: property.phone.isEmpty ? '—' : property.phone),
            _DetailRow(label: 'Email', value: property.email.isEmpty ? '—' : property.email),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Check-in / Check-out Times',
          icon: Icons.access_time_rounded,
          fields: [
            _DetailRow(label: 'Check-in Time', value: property.checkInTime),
            _DetailRow(label: 'Check-out Time', value: property.checkOutTime),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Status',
          icon: Icons.toggle_on_outlined,
          fields: [
            _DetailRow(
              label: 'Active',
              value: property.isActive ? 'Yes' : 'No',
              valueStyle: TextStyle(
                color: property.isActive ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
                fontWeight: FontWeight.w600,
              ),
            ),
            if (property.createdAt != null)
              _DetailRow(label: 'Created At', value: _formatDateTime(property.createdAt!)),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'C-Form Configuration (JSON)',
          icon: Icons.description_outlined,
          fields: [
            _DetailRow(
              label: '',
              value: property.cformConfig.isEmpty ? '{}' : const JsonEncoder.withIndent('  ').convert(property.cformConfig),
              fullWidth: true,
              monospace: true,
              valueStyle: const TextStyle(fontSize: 11),
            ),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Tax / GST Configuration (JSON)',
          icon: Icons.receipt_long_outlined,
          fields: [
            _DetailRow(
              label: '',
              value: property.taxConfig.isEmpty ? '{}' : const JsonEncoder.withIndent('  ').convert(property.taxConfig),
              fullWidth: true,
              monospace: true,
              valueStyle: const TextStyle(fontSize: 11),
            ),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Cancellation Policy (JSON)',
          icon: Icons.rule_outlined,
          fields: [
            _DetailRow(
              label: '',
              value: property.cancellationPolicy.isEmpty ? '{}' : const JsonEncoder.withIndent('  ').convert(property.cancellationPolicy),
              fullWidth: true,
              monospace: true,
              valueStyle: const TextStyle(fontSize: 11),
            ),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: 'Buildings & Rooms Summary',
          icon: Icons.domain_rounded,
          fields: [
            _DetailRow(label: 'Total Buildings', value: property.buildingsCount.toString()),
            _DetailRow(label: 'Total Rooms', value: property.roomsCount.toString()),
          ],
          cardBg: cardBg,
          borderColor: borderColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
      ],
    );
  }

  String _formatDateTime(String iso) {
    try {
      return DateFormat('MMM d, yyyy • HH:mm').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_DetailRow> fields;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _DetailCard({
    required this.title,
    required this.icon,
    required this.fields,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          ...fields.map((f) => f),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool monospace;
  final bool fullWidth;
  final TextStyle? valueStyle;

  const _DetailRow({
    required this.label,
    required this.value,
    this.monospace = false,
    this.fullWidth = false,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark ? Colors.white70 : const Color(0xFF64748B);

    if (fullWidth) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SelectableText(
          value,
          style: valueStyle ??
              TextStyle(
                fontSize: 12,
                color: textSecondary,
                fontFamily: monospace ? 'monospace' : null,
              ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) ...[
            SizedBox(
              width: 160,
              child: Text(label, style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.w600)),
            ),
          ] else
            const SizedBox(width: 160),
          Expanded(
            child: SelectableText(
              value,
              style: valueStyle ??
                  TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                    fontFamily: monospace ? 'monospace' : null,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditPropertyForm extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController codeCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController cityCtrl;
  final TextEditingController stateCtrl;
  final TextEditingController gstinCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController checkInCtrl;
  final TextEditingController checkOutCtrl;
  final TextEditingController cformConfigCtrl;
  final TextEditingController taxConfigCtrl;
  final TextEditingController cancellationPolicyCtrl;
  final bool isActive;
  final ValueChanged<bool> onActiveChanged;
  final VoidCallback onPickCheckIn;
  final VoidCallback onPickCheckOut;
  final bool isSaving;
  final Color textPrimary;
  final Color textSecondary;
  final Color inputBg;
  final Color borderColor;

  const _EditPropertyForm({
    required this.nameCtrl,
    required this.codeCtrl,
    required this.addressCtrl,
    required this.cityCtrl,
    required this.stateCtrl,
    required this.gstinCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.checkInCtrl,
    required this.checkOutCtrl,
    required this.cformConfigCtrl,
    required this.taxConfigCtrl,
    required this.cancellationPolicyCtrl,
    required this.isActive,
    required this.onActiveChanged,
    required this.onPickCheckIn,
    required this.onPickCheckOut,
    required this.isSaving,
    required this.textPrimary,
    required this.textSecondary,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final timeRegex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

    return Column(
      children: [
        _SectionCard(
          title: 'Basic Information',
          icon: Icons.info_outline_rounded,
          children: [
            _FormField(
              label: 'Property Name *',
              controller: nameCtrl,
              hint: 'e.g., Grand Hotel',
              inputBg: inputBg,
              borderColor: borderColor,
              validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            _FormField(
              label: 'Property Code',
              controller: codeCtrl,
              hint: 'e.g., GH01',
              inputBg: inputBg,
              borderColor: borderColor,
              maxLength: 50,
            ),
            const SizedBox(height: 12),
            _FormField(
              label: 'Address *',
              controller: addressCtrl,
              hint: 'Street address',
              inputBg: inputBg,
              borderColor: borderColor,
              maxLines: 2,
              validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _FormField(
                    label: 'City',
                    controller: cityCtrl,
                    hint: 'e.g., Kolkata',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 100,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FormField(
                    label: 'State',
                    controller: stateCtrl,
                    hint: 'e.g., West Bengal',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 100,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Contact & Tax',
          icon: Icons.contact_phone_outlined,
          children: [
            _FormField(
              label: 'GSTIN',
              controller: gstinCtrl,
              hint: '15-char GSTIN (max 20 chars)',
              inputBg: inputBg,
              borderColor: borderColor,
              maxLength: 20,
              helperText: 'Standard GSTIN is 15 characters. Max 20 enforced to prevent DB truncation.',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _FormField(
                    label: 'Phone',
                    controller: phoneCtrl,
                    hint: '+91 98765 43210',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 30,
                    keyboardType: TextInputType.phone,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FormField(
                    label: 'Email',
                    controller: emailCtrl,
                    hint: 'info@hotel.com',
                    inputBg: inputBg,
                    borderColor: borderColor,
                    maxLength: 150,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Check-in / Check-out Times (24-hour HH:mm)',
          icon: Icons.access_time_rounded,
          children: [
            Row(
              children: [
                Expanded(
                  child: _TimeField(
                    label: 'Check-in Time *',
                    controller: checkInCtrl,
                    onTap: onPickCheckIn,
                    inputBg: inputBg,
                    borderColor: borderColor,
                    validator: (v) => timeRegex.hasMatch(v?.trim() ?? '') ? null : 'Use HH:mm format',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeField(
                    label: 'Check-out Time *',
                    controller: checkOutCtrl,
                    onTap: onPickCheckOut,
                    inputBg: inputBg,
                    borderColor: borderColor,
                    validator: (v) => timeRegex.hasMatch(v?.trim() ?? '') ? null : 'Use HH:mm format',
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'C-Form Configuration (JSON)',
          icon: Icons.description_outlined,
          children: [
            _JsonTextField(
              label: 'C-Form Config',
              controller: cformConfigCtrl,
              inputBg: inputBg,
              borderColor: borderColor,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Tax / GST Configuration (JSON)',
          icon: Icons.receipt_long_outlined,
          children: [
            _JsonTextField(
              label: 'Tax Config',
              controller: taxConfigCtrl,
              inputBg: inputBg,
              borderColor: borderColor,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Cancellation Policy (JSON)',
          icon: Icons.rule_outlined,
          children: [
            _JsonTextField(
              label: 'Cancellation Policy',
              controller: cancellationPolicyCtrl,
              inputBg: inputBg,
              borderColor: borderColor,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Status',
          icon: Icons.toggle_on_outlined,
          children: [
            SwitchListTile(
              title: const Text('Property Active', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Inactive properties are hidden from operations'),
              value: isActive,
              onChanged: onActiveChanged,
              activeThumbColor: const Color(0xFF16A34A),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final String? helperText;
  final Color inputBg;
  final Color borderColor;

  const _FormField({
    required this.label,
    required this.controller,
    this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
    this.helperText,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLength: maxLength,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            isDense: true,
            filled: true,
            fillColor: inputBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 2)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFEF4444))),
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onTap;
  final String? Function(String?)? validator;
  final Color inputBg;
  final Color borderColor;

  const _TimeField({
    required this.label,
    required this.controller,
    required this.onTap,
    this.validator,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          validator: validator,
          decoration: InputDecoration(
            hintText: 'HH:mm',
            suffixIcon: const Icon(Icons.access_time_rounded, size: 18),
            isDense: true,
            filled: true,
            fillColor: inputBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 2)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFEF4444))),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}

class _JsonTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Color inputBg;
  final Color borderColor;

  const _JsonTextField({
    required this.label,
    required this.controller,
    required this.inputBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: 6,
          minLines: 4,
          decoration: InputDecoration(
            hintText: '{}',
            isDense: true,
            filled: true,
            fillColor: inputBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 2)),
            contentPadding: const EdgeInsets.all(12),
          ),
          style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
        ),
      ],
    );
  }
}