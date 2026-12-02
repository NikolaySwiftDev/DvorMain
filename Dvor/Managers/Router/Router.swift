
import UIKit
import MapKit
import SafariServices

protocol RouterMain: AnyObject {
    var navigationController: UINavigationController { get set }
    var builder: BuilderProtocol { get set }
    var appCoordinator: AppCoordinatorProtocol? { get set }
}

protocol RouterMainProtocol: RouterMain {

    // Navigation
    func pushVC(_ vc: UIViewController)
    func presentVC(_ vc: UIViewController)
    func popVC()
    func dismiss()
    func setVC(_ vc: UIViewController)
    func openLink(_ url: URL)

    // Screens
    func pushHomeVC()
    func pushRegistVC(isNewAcc: Bool)
    func pushAuthVC()
    func pushProfileVC(model: UserModel?)
    func pushDetailVC(model: DetailModel)
    func pushDetailOrgInfo(model: OrganizatorModel)
    func pushCreateEvent(date: Date)
    func pushEventsMapVC(events: [EventModel])
    func pushMapLocationPickerVC(city: CityModel, onLocationSelected: @escaping (String, Double, Double) -> Void)
    func pushSettingsVC()
    func pushBlockedUsersVC()
    
    // Alerts
    func showEmailPrompt(title: String, message: String?, placeholder: String, confirmTitle: String, onConfirm: @escaping (String) -> Void)
    func showAlertWithTitle(_ title: String)
    func showAlertWithCompletion(_ title: String, completion: (()->())?)
    func showBottomSheetAlertForUser(model: UserModel, onReport: (() -> Void)?, onBlock: (() -> Void)?)
    func showAlertConfigur(title: String, message: String?, titleActionButton: String?, handelr: @escaping () -> Void)
    func showShareSheet(items: [Any], completion: @escaping (Bool) -> Void)
    func showEditAlert(model: UserModel)
    func showPasswordPrompt(title: String, message: String?, placeholder: String,confirmTitle: String, onConfirm: @escaping (String) -> Void)
    func showReportReasons(onSelect: @escaping (ReportModel.Reason) -> Void)

    // Map
    func showLocationOnMap(location: String)
}

final class Router: RouterMainProtocol {

    // MARK: - Properties
    var navigationController: UINavigationController
    var builder: BuilderProtocol
    weak var appCoordinator: AppCoordinatorProtocol?

    // MARK: - Init

    init(
        navigationController: UINavigationController,
        builder: BuilderProtocol
    ) {
        self.navigationController = navigationController
        self.builder = builder
    }

    // MARK: - Navigation

    func pushVC(_ vc: UIViewController) {
        navigationController.pushViewController(vc, animated: true)
    }

    func presentVC(_ vc: UIViewController) {
        navigationController.present(vc, animated: true)
    }

    func popVC() {
        navigationController.popViewController(animated: true)
    }

    func dismiss() {
        navigationController.dismiss(animated: true)
    }

    func setVC(_ vc: UIViewController) {
        navigationController.setViewControllers([vc], animated: true)
    }
    
    func openLink(_ url: URL) {
        let safari = SFSafariViewController(url: url)
        presentVC(safari)
    }

    func pushHomeVC() {
        let vc = builder.createHomeVC(router: self, coordinator: appCoordinator)
        setVC(vc)
    }
    
    func pushAuthVC() {
        let vc = builder.createAuthVC(router: self)
        pushVC(vc)
    }
    
    func pushRegistVC(isNewAcc: Bool) {
        appCoordinator?.showOnboarding(isNewAccount: isNewAcc)
    }

    func pushDetailVC(model: DetailModel) {
//        AppAnalytics.log(.matchDetailView)
        let vc = builder.createDetailVC(router: self, model: model)
        pushVC(vc)
    }

    func pushProfileVC(model: UserModel?) {
        let vc = builder.createProfileVC(router: self, model: model)
        pushVC(vc)
    }

    func pushCreateEvent(date: Date) {
        let vc = builder.createCreateEventVC(router: self, date: date)
        pushVC(vc)
    }

    func pushDetailOrgInfo(model: OrganizatorModel) {
        let vc = builder.createDetailOrgInfo(router: self, model: model)
        vc.modalPresentationStyle = .popover
        presentVC(vc)
    }
    
    func pushEventsMapVC(events: [EventModel]) {
        let vc = builder.createEventsMapVC(router: self, events: events)
        pushVC(vc)
    }
    
    func pushMapLocationPickerVC(city: CityModel, onLocationSelected: @escaping (String, Double, Double) -> Void) {

        let vc = builder.createMapLocationPickerVC(router: self, city: city)
        vc.onLocationSelected = onLocationSelected
        pushVC(vc)
    }
    
    func pushSettingsVC() {
        let vc = builder.createSettingsVC(router: self, appCoordinator: appCoordinator)
        pushVC(vc)
    }

    func pushBlockedUsersVC() {
        let vc = builder.createBlockedUsersVC(router: self)
        pushVC(vc)
    }

    // MARK: - Alerts
    func showEmailPrompt(title: String,
                         message: String?,
                         placeholder: String,
                         confirmTitle: String,
                         onConfirm: @escaping (String) -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.keyboardType = .emailAddress
            textField.textContentType = .emailAddress
            textField.autocapitalizationType = .none
            textField.autocorrectionType = .no
            textField.placeholder = placeholder
        }
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default) { [weak alert] _ in
            onConfirm(alert?.textFields?.first?.text ?? "")
        })
        alert.addAction(UIAlertAction(title: "common.cancel".loc, style: .cancel))
        presentVC(alert)
    }

    func showAlertWithTitle(_ title: String) {

        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok".loc, style: .default))
        presentVC(alert)
    }
    
    func showAlertWithCompletion(_ title: String, completion: (() -> ())?) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok".loc, style: .default) {  _ in
            completion?()
        })
        presentVC(alert)
    }

    func showAlertConfigur(title: String, message: String?, titleActionButton: String?, handelr: @escaping () -> Void) {

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: titleActionButton,
                                      style: .default) { _ in
                handelr()
            }
        )

        alert.addAction(UIAlertAction(title: "common.cancel".loc, style: .cancel))
        presentVC(alert)
    }
    
    func showPasswordPrompt(title: String,
                            message: String?,
                            placeholder: String,
                            confirmTitle: String,
                            onConfirm: @escaping (String) -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.isSecureTextEntry = true
            textField.textContentType = .password
            textField.placeholder = placeholder
        }
        alert.addAction(UIAlertAction(title: confirmTitle, style: .destructive) { [weak alert] _ in
            onConfirm(alert?.textFields?.first?.text ?? "")
        })
        alert.addAction(UIAlertAction(title: "common.cancel".loc, style: .cancel))
        presentVC(alert)
    }

    func showBottomSheetAlertForUser(model: UserModel,
                                     onReport: (() -> Void)?,
                                     onBlock: (() -> Void)?) {

        let alert = UIAlertController(title: "common.user".loc, message: nil, preferredStyle: .actionSheet)

        alert.addAction(UIAlertAction(title: "common.profile".loc,
                                      style: .default) { [weak self] _ in
            self?.pushProfileVC(model: model)
        })

        if let onReport = onReport {
            alert.addAction(UIAlertAction(title: "report.action".loc,
                                          style: .default) { _ in
                onReport()
            })
        }

        if let onBlock = onBlock {
            alert.addAction(UIAlertAction(title: ModerationStrings.blockAction,
                                          style: .destructive) { _ in
                onBlock()
            })
        }

        alert.addAction(UIAlertAction(title: "common.cancel".loc, style: .cancel))

        presentVC(alert)
    }
    
    
    func showEditAlert(model: UserModel) {
        let alert = UIAlertController(title: "alert.change".loc, message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "alert.nickname".loc, style: .default) { [weak self] _ in
            self?.pushEditNickname(model: model)
        })
        
        alert.addAction(UIAlertAction(title: "alert.avatar".loc, style: .default) { [weak self] _ in
            self?.pushEditAvatar(model: model)
        })
        
        alert.addAction(UIAlertAction(title: "alert.geo".loc, style: .default) { [weak self] _ in
            self?.pushEditGeo(model: model)
        })
        
        alert.addAction(UIAlertAction( title: "common.cancel".loc,style: .destructive))
        
        presentVC(alert)
    }
    

    func showShareSheet(items: [Any], completion: @escaping (Bool) -> Void) {

        let activityVC = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )

        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = navigationController.view
            popover.sourceRect = CGRect(
                x: navigationController.view.bounds.midX,
                y: navigationController.view.bounds.midY,
                width: 0,
                height: 0
            )
            popover.permittedArrowDirections = []
        }

        activityVC.completionWithItemsHandler = { _, completed, _, _ in
            completion(completed)
        }

        presentVC(activityVC)
    }

    // MARK: - Map
    func showLocationOnMap(location: String) {

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = location

        MKLocalSearch(request: request).start { response, _ in
            guard let item = response?.mapItems.first else {
                AppLogger.log("Location not found")
                return
            }

            item.name = location
            item.openInMaps()
        }
    }
    
    // MARK: - Report
    func showReportReasons(onSelect: @escaping (ReportModel.Reason) -> Void) {
        let alert = UIAlertController(title: ModerationStrings.reportTitle,
                                      message: ModerationStrings.reportMessage,
                                      preferredStyle: .alert)

        ReportModel.Reason.allCases.forEach { reason in
            alert.addAction(UIAlertAction(title: reason.title, style: .default) { _ in
                onSelect(reason)
            })
        }
        alert.addAction(UIAlertAction(title: "common.cancel".loc, style: .cancel))
        presentVC(alert)
    }
    
    deinit {
        AppLogger.log(#function, self)
    }
}

extension Router {
    private func pushEditNickname(model: UserModel) {
        let vc = builder.createEditNickname(router: self, userModel: model)
        pushVC(vc)
    }
    
    private func pushEditAvatar(model: UserModel) {
        let vc = builder.createEditAvatar(router: self, userModel: model)
        pushVC(vc)
    }
    
    private func pushEditGeo(model: UserModel) {
        let vc = builder.createEditGeo(router: self, userModel: model)
        pushVC(vc)
    }
}
