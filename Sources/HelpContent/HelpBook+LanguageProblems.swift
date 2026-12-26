import Foundation

extension HelpBook {
    /// The mistake in the language tag, if there is one.
    ///
    /// `Locale.Language` accepts all text, and also an underscore in place of
    /// a hyphen. Thus, this looks at the form of the tag, and then makes sure
    /// that ISO has the language.
    var unknownLanguage: [HelpBookProblem] {
        let hasCorrectForm = language.wholeMatch(of: /[A-Za-z]{2,3}(?:-[A-Za-z0-9]{1,8})*/) != nil
        let code = Locale.Language(identifier: language).languageCode
        return hasCorrectForm && code?.isISOLanguage == true ? [] : [.unknownLanguage(language)]
    }
}
