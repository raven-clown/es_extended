var locale = [];

/**
 * Similar to the concept of gettext, this function returns the
 * localized string for the parsed string. The function supports
 * wrapping.
 *
 * @param {string} args The string we want localized
 * @return {string} Returns the localized string
 *
 */
function _U() {
	var args = arguments;
	var string = args[0];

	// Was a string specified?
	if (!string) {
		console.log('locale.js: no string was parsed');
		return 'locale.js: no string was parsed';
	}

	// Has the locale file been set?
	if (locale.length === 0) {
		console.log('locale.js: no locale has been set');
		return 'locale.js: no locale has been set';
	}

	// Does the translation exist?
	if (!locale[string]) {
		console.log('locale.js: translation [{0}] does not exist'.format(string));
		return 'locale.js: translation [{0}] does not exist'.format(string);
	}

	// Do we need to format the string?
	if (args.length === 1) {
		return capitalize(locale[string]);
	} else {
		return formatString(args);
	}
}

function formatString(args) {
	var string = capitalize(locale[args[0]]);

	for (var i = 1; i < args.length; i++) {
		string = string.replace(/%s/, args[i]);
	}

	return string;
}

function capitalize(string) {
	return string[0].toUpperCase() + string.slice(1);
}

String.prototype.format = function () {
	var values = arguments;
	var pieces = String(this).split(/\{(\d+)\}/);

	for (var i = 1; i < pieces.length; i += 2) {
		var value = values[pieces[i]];
		pieces[i] = value === undefined ? '{' + pieces[i] + '}' : ''.concat(value);
	}

	return pieces.join('');
};
