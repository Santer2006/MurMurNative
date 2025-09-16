import SwiftUI

struct ContactActionHelper {
    static func showAction(for number: String, call: @escaping () -> Void, message: @escaping () -> Void) -> ConfirmationDialogContent {
        ConfirmationDialogContent(
            title: "Выберите действие",
            message: number,
            actions: [
                .default(Text("Позвонить"), action: call),
                .default(Text("Написать"), action: message),
                .cancel(Text("Отмена"))
            ]
        )
    }
}

struct ConfirmationDialogContent {
    let title: String
    let message: String
    let actions: [Alert.Button]
}
