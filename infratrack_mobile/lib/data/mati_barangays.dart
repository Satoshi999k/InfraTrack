class MatiCityBarangay {
  const MatiCityBarangay({required this.label, required this.value});

  final String label;
  final String value;
}

const matiCityBarangays = <MatiCityBarangay>[
  MatiCityBarangay(label: 'Badas', value: 'Badas'),
  MatiCityBarangay(label: 'Bobon', value: 'Bobon'),
  MatiCityBarangay(label: 'Buso', value: 'Buso'),
  MatiCityBarangay(label: 'Cabuaya (renamed Dawan in 1957)', value: 'Dawan'),
  MatiCityBarangay(label: 'Central (City Proper)', value: 'Barangay Central'),
  MatiCityBarangay(label: 'Culian', value: 'Culian'),
  MatiCityBarangay(label: 'Dahican', value: 'Dahican'),
  MatiCityBarangay(label: 'Danao', value: 'Danao'),
  MatiCityBarangay(label: 'Dawan', value: 'Dawan'),
  MatiCityBarangay(label: 'Don Enrique Lopez', value: 'Don Enrique Lopez'),
  MatiCityBarangay(label: 'Don Martin Marundan', value: 'Don Martin Marundan'),
  MatiCityBarangay(
    label: 'Don Salvador Lopez, Sr.',
    value: 'Don Salvador Lopez, Sr.',
  ),
  MatiCityBarangay(label: 'Langka', value: 'Langka'),
  MatiCityBarangay(label: 'Lawigan', value: 'Lawigan'),
  MatiCityBarangay(label: 'Libudon', value: 'Libudon'),
  MatiCityBarangay(label: 'Luban', value: 'Luban'),
  MatiCityBarangay(label: 'Macambol', value: 'Macambol'),
  MatiCityBarangay(label: 'Mamali', value: 'Mamali'),
  MatiCityBarangay(label: 'Matiao', value: 'Matiao'),
  MatiCityBarangay(label: 'Mayo', value: 'Mayo'),
  MatiCityBarangay(label: 'Sainz', value: 'Sainz'),
  MatiCityBarangay(label: 'Sanghay', value: 'Sanghay'),
  MatiCityBarangay(label: 'Tagabakid', value: 'Tagabakid'),
  MatiCityBarangay(label: 'Tagbinonga', value: 'Tagbinonga'),
  MatiCityBarangay(label: 'Taguibo', value: 'Taguibo'),
  MatiCityBarangay(label: 'Tamisan', value: 'Tamisan'),
];

List<MatiCityBarangay> filterMatiCityBarangays(String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return matiCityBarangays;

  return matiCityBarangays
      .where(
        (barangay) => barangay.label.toLowerCase().contains(normalizedQuery),
      )
      .toList(growable: false);
}
