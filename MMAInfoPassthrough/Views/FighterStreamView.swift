import SwiftUI

struct FighterStreamView: View {
    @StateObject private var vm = FighterStreamViewModel()

    var body: some View {
        VStack {
            List(vm.fighters, id: \.name) { fighter in
                Text(fighter.name)
            }

            Button("Start Streaming Fighters") {
                vm.startStreaming()
            }
        }
    }
}

