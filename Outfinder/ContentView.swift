import SwiftUI
import PhotosUI

struct ContentView: View {
    var body: some View {
        TabView {
            // 1. Sayfa: Dolabım
            WardrobeView()
                .tabItem {
                    Image(systemName: "tshirt") // İkon
                    Text("Wardrobe") // Yazı
                }
            
            // 2. Sayfa: Kombin Önerisi
            CombineView()
                .tabItem {
                    Image(systemName: "wand.and.stars")
                    Text("Combine")
                }
            
            // 3. Sayfa: Profil
            ProfileView()
                .tabItem {
                    Image(systemName: "person.circle")
                    Text("Profile")
                }
        }
        .accentColor(.blue) // Seçili ikonun rengi
    }
}

// --- Alt Sayfalar (Şimdilik içi boş taslaklar) ---

struct WardrobeView: View {
    // Başlangıç verileri
    @State var sampleClothes: [ClothingItem] = [
            ClothingItem(icon: "tshirt", color: .blue, type: "Gömlek"),
            ClothingItem(icon: "shoe", color: .black, type: "Ayakkabı")
        ]
        
        let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        
        // Fotoğraf seçici için değişken
        @State private var selectedItem: PhotosPickerItem? = nil
        
        // --- YENİ EKLEMELER (Bekleme Odası) ---
        @State private var showAddSheet = false // Pencere açık mı kapalı mı?
        @State private var tempImage: UIImage? = nil // Seçilen fotoyu geçici tutan yer
        @State private var tempName: String = "" // Kullanıcının yazacağı isim
        
        var body: some View {
            NavigationView {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 15) {
                        ForEach(sampleClothes) { item in
                            VStack {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 15)
                                        .fill(Color.gray.opacity(0.1))
                                        .aspectRatio(1, contentMode: .fit)
                                    
                                    if let realImage = item.userImage {
                                        Image(uiImage: realImage)
                                            .resizable()
                                            .scaledToFill()
                                            .layoutPriority(-1)
                                            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                                            .clipped()
                                            .cornerRadius(15)
                                    } else {
                                        Image(systemName: item.icon)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 40)
                                            .foregroundColor(item.color)
                                    }
                                }
                                Text(item.type)
                                    .font(.caption)
                                    .bold()
                            }
                        }
                    }
                    .padding()
                }
                .navigationTitle("Dolabım")
                .toolbar {
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .onChange(of: selectedItem) { newItem in
                        Task {
                            // Fotoğrafı yükle ve "Bekleme Odasına" al
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                if let uiImage = UIImage(data: data) {
                                    tempImage = uiImage
                                    showAddSheet = true // <--- Pencereyi AÇ
                                    selectedItem = nil // Seçiciyi sıfırla
                                }
                            }
                        }
                    }
                }
                // --- AÇILIR PENCERE (SHEET) KODU ---
                .sheet(isPresented: $showAddSheet) {
                    NavigationView {
                        Form {
                            Section(header: Text("Kıyafet Görseli")) {
                                if let img = tempImage {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 200)
                                        .cornerRadius(10)
                                        .frame(maxWidth: .infinity) // Ortalamak için
                                }
                            }
                            
                            Section(header: Text("Kıyafet Bilgileri")) {
                                TextField("Örn: Mavi Gömlek", text: $tempName)
                            }
                            
                            .disabled(tempImage == nil) // Resim yoksa buton çalışmasın
                        }
                        .navigationTitle("Yeni Kıyafet Ekle")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") {
                                    showAddSheet = false
                                }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Add") {
                                    if let img = tempImage {
                                        let newCloth = ClothingItem(
                                            userImage: img,
                                            type: tempName.isEmpty ? "İsimsiz" : tempName
                                        )
                                        withAnimation {
                                            sampleClothes.append(newCloth)
                                        }
                                    }
                                    // Temizlik ve Kapatma
                                    tempName = ""
                                    tempImage = nil
                                    showAddSheet = false
                                }
                            }
                        }
                    }
                }
            }
        }
}

// 4. MODEL: Bir kıyafetin neye benzediğini tanımlayan basit yapı
struct ClothingItem: Identifiable {
    let id = UUID()     // Her kıyafetin benzersiz bir kimliği olur
    var icon: String = "photo"
    var userImage: UIImage? = nil
    var color: Color = .gray   // Temsili renk
    var type: String    // Gömlek, Pantolon vb.
}


struct CombineView: View {
    var body: some View {
        NavigationView {
            Text("Yapay Zeka Önerileri Buraya Gelecek")
                .navigationTitle("Outfit Wizard")
        }
    }
}

struct ProfileView: View {
    var body: some View {
        NavigationView {
            Text("Kullanıcı Ayarları")
                .navigationTitle("Profile")
        }
    }
}

// Önizleme (Preview) kodu
#Preview {
    ContentView()
}
