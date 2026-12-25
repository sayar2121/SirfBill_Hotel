/// Admin Property Details Screen - Main Screen
library;

import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ConsumerStatefulWidget, ConsumerState;
import 'package:intl/intl.dart';
import '../../../widgets/app_skeletons.dart';
import '../../../widgets/app_toast.dart' show AppToast, AppNotificationType;
import '../../../shared/widgets/app_button.dart' show AppButton, ButtonType;
import '../../../shared/widgets/app_card.dart' show AppCard;
import '../models/hotel_property_model.dart';
import '../services/hotel_property_service.dart';
import 'property_detail_view.dart';
import 'property_edit_form.dart';

part 'property_details_screen_widgets.dart';
part 'property_details_screen_subwidgets.dart';
part 'property_details_change_helpers.dart';

class HotelPropertyDetailsScreen extends ConsumerStatefulWidget {
  const HotelPropertyDetailsScreen({super.key});

  @override
  ConsumerState<HotelPropertyDetailsScreen> createState() =>
      _HotelPropertyDetailsScreenState();
}

class _HotelPropertyDetailsScreenState
    extends ConsumerState<HotelPropertyDetailsScreen> {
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
    _cformConfigCtrl.text =
        const JsonEncoder.withIndent('  ').convert(p.cformConfig);
    _taxConfigCtrl.text =
        const JsonEncoder.withIndent('  ').convert(p.taxConfig);
    _cancellationPolicyCtrl.text =
        const JsonEncoder.withIndent('  ').convert(p.cancellationPolicy);
    _isActive = p.isActive;
  }

  void _showToast(String message,
      {AppNotificationType type = AppNotificationType.info,
      Duration duration = const Duration(seconds: 3)}) {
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
      _showToast('GSTIN must be at most 20 characters.',
          type: AppNotificationType.error);
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      _showToast('Property name is required.', type: AppNotificationType.error);
      return;
    }
    if (_addressCtrl.text.trim().isEmpty) {
      _showToast('Property address is required.',
          type: AppNotificationType.error);
      return;
    }

    // Validate time format HH:mm
    final timeRegex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');
    if (!timeRegex.hasMatch(_checkInCtrl.text.trim())) {
      _showToast('Check-in time must be in HH:mm format (24-hour).',
          type: AppNotificationType.error);
      return;
    }
    if (!timeRegex.hasMatch(_checkOutCtrl.text.trim())) {
      _showToast('Check-out time must be in HH:mm format (24-hour).',
          type: AppNotificationType.error);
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
        _showToast(warning,
            type: AppNotificationType.warning,
            duration: const Duration(seconds: 6));
      } else {
        // Refresh details after successful update
        await _loadPropertyDetails(_selectedProperty!.id);
        setState(() => _isEditing = false);
        _showToast('Property details updated successfully.',
            type: AppNotificationType.success);
      }
    } catch (e) {
      if (!mounted) return;
      _showToast(HotelPropertyService.extractErrorMessage(e),
          type: AppNotificationType.error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickTime(
      TextEditingController controller, FocusNode focusNode) async {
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
                    child: const Icon(Icons.apartment_rounded,
                        size: 22, color: Color(0xFF1D4ED8)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Property Details & Settings',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('View and edit property information',
                          style: TextStyle(fontSize: 12, color: textSecondary)),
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
                    icon: _isSaving
                        ? Icons.hourglass_empty_rounded
                        : Icons.save_outlined,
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
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: inputBg,
                          ),
                          items: _properties.map((p) {
                            return DropdownMenuItem<String>(
                              value: p.id,
                              child:
                                  Text(p.name, overflow: TextOverflow.ellipsis),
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
                        _PropertyStatusChip(
                            isActive: _selectedProperty!.isActive),
                      ],
                    ],
                  ),
                  if (_selectedProperty != null && !_isLoadingDetails) ...[
                    const SizedBox(height: 16),
                    _PropertyBasicInfo(
                        property: _selectedProperty!,
                        textSecondary: textSecondary),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Full Details / Edit Form
          if (_selectedProperty != null && !_isLoadingDetails) ...[
            if (_isEditing)
              PropertyEditForm(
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
              PropertyDetailView(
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
