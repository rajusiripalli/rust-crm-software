// one error type for the whole api

use axum::{
    http::StatusCode,
    response::{IntoResponse, Response},
    Json,
};
use serde_json::json;


#[derive(Debug)]
enum AppError {
    BadRequest(String),
    Unauthorized,
    Forbidden,
    NotFound(&'static str),
    Conflict(String),
    Internal
}

pub type AppResult<T> = Result<T, AppError>;

impl IntoResponse for AppError {

    fn into_response(self)  -> Response {
        let(status, message) = match self {
                // 400: డేటా తప్పుగా పంపినప్పుడు (Dynamic String)
            AppError::BadRequest(msg) => (StatusCode::BAD_REQUEST, msg),
            
            // 401: లాగిన్ అవ్వనప్పుడు
            AppError::Unauthorized => (StatusCode::UNAUTHORIZED, "Unauthorized access".to_string()),
            
            // 403: పర్మిషన్ లేనప్పుడు
            AppError::Forbidden => (StatusCode::FORBIDDEN, "Forbidden".to_string()),
            
            // 404: డేటా దొరకనప్పుడు (Static str ని String గా మారుస్తున్నాం)
            AppError::NotFound(msg) => (StatusCode::NOT_FOUND, msg.to_string()),
            
            // 409: డూప్లికేట్ డేటా ఉన్నప్పుడు
            AppError::Conflict(msg) => (StatusCode::CONFLICT, msg),
            
            // 500: సర్వర్ లేదా డేటాబేస్ ఎర్రర్ వచ్చినప్పుడు
            AppError::Internal => (StatusCode::INTERNAL_SERVER_ERROR, "Internal server error".to_string()),
        };   
        (status, Json(json!({"error": message}))).into_response()
     }
}

impl From<sqlx::Error> for AppError {
    fn from(err: sqlx::Error) -> Self {
        match &err {
            // 1. డేటాబేస్‌లో రికార్డ్ దొరకనప్పుడు -> 404 Not Found
            sqlx::Error::RowNotFound => AppError::NotFound("Record"),

            // 2. డూప్లికేట్ డేటా (Unique constraint - ఉదా: అదే email మళ్ళీ ఇస్తే) -> 409 Conflict
            sqlx::Error::Database(db_err) if db_err.is_unique_violation() => {
                AppError::Conflict("Record already exists".to_string())
            }

            // 3. మిగిలిన ఏ డేటాబేస్ ఎర్రర్ వచ్చినా (Connection fail, SQL syntax error...) -> 500 Internal
            _ => {
                tracing::error!("Database error: {:?}", err); // సర్వర్ లాగ్స్ లో అసలు ఎర్రర్ ప్రింట్ చేస్తాం
                AppError::Internal
            }
        }
    }
}

pub fn one_of(value: &str, allowed: &[&str], field: &str) -> AppResult<()> {
    if allowed.contains(&value) {
        Ok(())
    } else {
        Err(AppError::BadRequest(format!(
            "{field} must be one of: {}",
            allowed.join(", ")
        )))
    }
}


pub fn require(value: &str, field: &str) -> AppResult<()> {
    if value.trim().is_empty() {
        Err(AppError::BadRequest(format!("{field} is required")))
    } else {
        Ok(())
    }
}


#[cfg(test)]
mod test {
    use super::*;
    #[test]
    //balnk test should be rejected
    fn blank_text_rejected() {
        assert!(require(" ", "Name").is_err());
        assert!(require("Sarah", "Name").is_ok());
    }

    #[test]
    //only listed values should pass
    fn only_listed_values_pass() {
        assert!(one_of("Sarah", &["Sarah", "John"], "Name").is_ok());
        assert!(one_of("Mary", &["Sarah", "John"], "Name").is_err()); // ఇక్కడ .is_err() ఉండాలి
    }

}