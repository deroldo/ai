use serde_json::Value;

pub struct Assertions;

impl Assertions {
    #[allow(dead_code)]
    pub fn json_path_assert_eq(json: &str, path: &str, expected: &str) {
        let values: Vec<Value> = jsonpath_lib::select_as(json, path).unwrap();
        let value = values
            .get(0)
            .unwrap_or_else(|| panic!("path '{path}' not found in JSON"));

        let actual = if value.is_string() {
            value.as_str().unwrap().to_string()
        } else {
            value.to_string()
        };

        assert_eq!(actual, expected, "JSON path '{path}'");
    }

    #[allow(dead_code)]
    pub fn json_path_is_present(json: &str, path: &str) {
        let values: Vec<Value> = jsonpath_lib::select_as(json, path).unwrap();
        assert!(
            !values.is_empty() && !values[0].is_null(),
            "expected '{path}' to be present and non-null"
        );
    }

    #[allow(dead_code)]
    pub fn json_path_is_string(json: &str, path: &str) {
        let values: Vec<Value> = jsonpath_lib::select_as(json, path).unwrap();
        let value = values
            .get(0)
            .unwrap_or_else(|| panic!("path '{path}' not found in JSON"));
        assert!(
            value.is_string(),
            "expected '{path}' to be a string, got: {value}"
        );
    }

    #[allow(dead_code)]
    pub fn json_path_is_number(json: &str, path: &str) {
        let values: Vec<Value> = jsonpath_lib::select_as(json, path).unwrap();
        let value = values
            .get(0)
            .unwrap_or_else(|| panic!("path '{path}' not found in JSON"));
        assert!(
            value.is_number(),
            "expected '{path}' to be a number, got: {value}"
        );
    }

    #[allow(dead_code)]
    pub fn json_path_is_null(json: &str, path: &str, is_null: bool) {
        let values: Vec<Value> = jsonpath_lib::select_as(json, path).unwrap();
        let actually_null = values.is_empty() || values[0].is_null();
        assert_eq!(actually_null, is_null, "expected '{path}' null={is_null}");
    }
}
