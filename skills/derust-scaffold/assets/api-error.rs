use derust::StatusCode;
use derust::httpx::{HttpError, HttpTags};
use serde_json::{Value, json};
use validator::{ValidationError, ValidationErrors, ValidationErrorsKind};

pub trait CustomValidationErrors {
    fn to_http_error(self, tags: &HttpTags) -> HttpError;
}

impl CustomValidationErrors for ValidationErrors {
    fn to_http_error(self, tags: &HttpTags) -> HttpError {
        let invalid_fields = extract_field_name_and_message_error(&self);

        HttpError::with_json(
            StatusCode::BAD_REQUEST,
            self.to_string(),
            json!({
                "message": "Dados inválidos",
                "details": "Os dados solicitados estão inválidos.",
                "fields": invalid_fields,
            }),
            tags.clone(),
        )
    }
}

fn extract_field_name_and_message_error(validation_errors: &ValidationErrors) -> Value {
    let mut json = json!({});

    validation_errors
        .errors()
        .iter()
        .for_each(|(field, error_kind)| {
            let key = field.to_string();
            match error_kind {
                ValidationErrorsKind::Struct(error) => {
                    if let Some(obj) = json.as_object_mut() {
                        obj.insert(key.clone(), extract_field_name_and_message_error(error));
                    }
                }
                ValidationErrorsKind::List(list) => {
                    let mut json_array = json!([]);
                    for (_, error) in list.iter() {
                        if let Some(array) = json_array.as_array_mut() {
                            array.push(extract_field_name_and_message_error(error));
                        }
                    }
                    if let Some(obj) = json.as_object_mut() {
                        obj.insert(key.clone(), json_array);
                    }
                }
                ValidationErrorsKind::Field(field_error) => {
                    if let Some(obj) = json.as_object_mut() {
                        obj.insert(
                            key.clone(),
                            Value::from(extract_field_error_code(field_error)),
                        );
                    }
                }
            }
        });

    json
}

fn extract_field_error_code(field: &[ValidationError]) -> String {
    field
        .iter()
        .map(|it| it.code.to_string())
        .collect::<Vec<String>>()
        .join(", ")
}
