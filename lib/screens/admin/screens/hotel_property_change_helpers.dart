part of 'hotel_property_details_screen.dart';

extension _HotelPropertyChangeHelpers on _HotelPropertyDetailsScreenState {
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
    checkAndAdd(
        'address', _selectedProperty!.address, _addressCtrl.text.trim());
    checkAndAdd('city', _selectedProperty!.city,
        _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim());
    checkAndAdd('state', _selectedProperty!.state,
        _stateCtrl.text.trim().isEmpty ? null : _stateCtrl.text.trim());
    checkAndAdd('gstin', _selectedProperty!.gstin,
        _gstinCtrl.text.trim().isEmpty ? null : _gstinCtrl.text.trim());
    checkAndAdd('phone', _selectedProperty!.phone,
        _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim());
    checkAndAdd('email', _selectedProperty!.email,
        _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim());
    checkAndAdd('check_in_time', _selectedProperty!.checkInTime,
        _checkInCtrl.text.trim());
    checkAndAdd('check_out_time', _selectedProperty!.checkOutTime,
        _checkOutCtrl.text.trim());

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
          : (jsonDecode(_cancellationPolicyCtrl.text.trim())
              as Map<String, dynamic>);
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
}
