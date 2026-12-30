# Use this error when an external location service
# cannot answer our request.
class LocationProviderUnavailableError(Exception):
    """The external location provider is unavailable."""


# Use this error when the external service sends information
# that we cannot safely understand or use.
class InvalidLocationProviderResponseError(Exception):
    """The external provider returned an invalid response."""
