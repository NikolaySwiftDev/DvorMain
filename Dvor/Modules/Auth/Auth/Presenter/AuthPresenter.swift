
import Foundation


protocol AuthPresenterProtocol: AnyObject {
    init(router: RouterMainProtocol,
         firebase: FirebaseAuthManagerProtocol,
         network: FirebaseDataManagerProtocol,
         storage: CityStorageProtocol
    )
    
    func signIn(email: String, password: String)
    func forgotPassword()
    func popVC()
}

final class AuthPresenter: AuthPresenterProtocol {

    let router: RouterMainProtocol
    let firebase: FirebaseAuthManagerProtocol
    let network: FirebaseDataManagerProtocol
    let storage: CityStorageProtocol
    
    init(router: RouterMainProtocol,
         firebase: FirebaseAuthManagerProtocol,
         network: FirebaseDataManagerProtocol,
         storage: CityStorageProtocol
    ) {
        self.router = router
        self.firebase = firebase
        self.network = network
        self.storage = storage
    }

    func signIn(email: String, password: String) {
        firebase.signIn(email: email, password: password) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let uid):
                network.fetchUser(idUser: uid) { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let success):
                        let city = success.toCityModel()
                        storage.updateCity(city)
                        router.pushHomeVC()
                    case .failure(_):
                        router.pushRegistVC(isNewAcc: false)
                    }
                }
            case .failure(let failure):
                router.showAlertWithTitle(failure.localizedDescription)
            }
        }
    }
    
    func forgotPassword() {
        router.showEmailPrompt(title: AuthConstants.resetTitle,
                               message: AuthConstants.resetMessage,
                               placeholder: AuthConstants.emailPlaceholder,
                               confirmTitle: AuthConstants.resetSend) { [weak self] email in
            guard let self = self else { return }
            let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)

            guard trimmed.isValidEmail else {
                router.showAlertWithTitle(AuthError.invalidEmailFormat.localizedDescription)
                return
            }

            firebase.sendPasswordReset(email: trimmed) { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .success:
                    router.showAlertWithTitle(AuthConstants.resetSent)
                case .failure(let error):
                    router.showAlertWithTitle(error.localizedDescription)
                }
            }
        }
    }
    
    func popVC() {
        router.popVC()
    }

    deinit {
        AppLogger.log(#function, self)
    }
}
