// User type options for profile update panel
const List<Map<String, String>> userTypeOptions = [
  {'display': 'ILM', 'value': 'ilm'},
  {'display': 'Super Intendant', 'value': 'super-intendant'},
  {'display': 'Supervisor', 'value': 'supervisor'},
  {'display': 'Senior', 'value': 'senior'},
  {'display': 'Cabin Crew A', 'value': 'cabin-crew-a'},
  {'display': 'Cabin Crew B', 'value': 'cabin-crew-b'},
  {'display': 'Contractual', 'value': 'contractual'},
];

// Example: Title options for Cabin Crew sign-up
const List<Map<String, String>> cabinCrewTitleOptions = [
  {'display': 'Cabin Crew', 'value': 'cabin-crew'},
  {'display': 'Supervisor', 'value': 'supervisor'},
  {'display': 'ILM', 'value': 'ilm'},
];

// Example: Title options for Pilot sign-up
const List<Map<String, String>> pilotTitleOptions = [
  {'display': 'Pilot', 'value': 'pilot'},
  {'display': 'Copilot', 'value': 'copilot'},
];

const List<Map<String, String>> userPositionOptions = [
  {'display': 'E', 'value': 'e', 'id': '1'},
  {'display': 'F/G', 'value': 'f/g', 'id': '2'},
  {'display': 'G2', 'value': 'g2', 'id': '3'},
  {'display': 'CCS', 'value': 'ccs', 'id': '4'},
  {'display': 'ILM', 'value': 'ilm', 'id': '5'},
];

/// MEA Request Form URL
const String kMeaRequestFormUrl =
    'https://acrobat.adobe.com/id/urn:aaid:sc:AP:334288aa-fc7c-41eb-a5d6-cc66ad72389a';

const String kMutualUrl =
    'https://acrobat.adobe.com/id/urn:aaid:sc:AP:027906cc-0820-4211-a649-4bb4f66bc143';

// Add more arrays or constants below as needed, e.g.:
// const List<String> genderOptions = ['Male', 'Female', 'Other'];
// const List<String> bloodTypes = ['A+', 'A-', 'B+', ...];

const List<Map<String, String>> genderOptions = [
  {'display': 'Male', 'value': 'male'},
  {'display': 'Female', 'value': 'female'},
  {'display': 'Other', 'value': 'other'},
];
const List<Map<String, String>> bloodTypesOptions = [
  {'display': 'A+', 'value': 'A+'},
  {'display': 'A-', 'value': 'A-'},
  {'display': 'B+', 'value': 'B+'},
  {'display': 'B-', 'value': 'B-'},
  {'display': 'AB+', 'value': 'AB+'},
  {'display': 'AB-', 'value': 'AB-'},
  {'display': 'O+', 'value': 'O+'},
  {'display': 'O-', 'value': 'O-'},
];
