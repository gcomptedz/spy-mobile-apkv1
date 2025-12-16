#!/usr/bin/env python3
"""
Script de teste para validar o sistema de coleta de arquivos
Simula envio de dados do dispositivo para o servidor
"""
import requests
import json
from datetime import datetime

# Configuração
SERVER_URL = "http://localhost:3000"
DEVICE_ID = "teste_device_123"

def test_health():
    """Testa se o servidor está rodando"""
    print("🔍 Testando conexão com servidor...")
    try:
        response = requests.get(f"{SERVER_URL}/api/health")
        if response.status_code == 200:
            print("✅ Servidor está rodando!")
            print(f"   {response.json()}")
            return True
        else:
            print(f"❌ Servidor retornou código: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Erro ao conectar: {e}")
        return False

def test_send_files():
    """Testa envio de lista de arquivos"""
    print("\n📂 Testando envio de arquivos...")
    
    files_data = {
        "deviceId": DEVICE_ID,
        "files": [
            {
                "name": "foto_teste.jpg",
                "path": "/storage/emulated/0/DCIM/Camera/foto_teste.jpg",
                "size": 2048576,
                "type": "image",
                "extension": "jpg",
                "modified": datetime.now().isoformat()
            },
            {
                "name": "documento.pdf",
                "path": "/storage/emulated/0/Download/documento.pdf",
                "size": 512000,
                "type": "document",
                "extension": "pdf",
                "modified": datetime.now().isoformat()
            },
            {
                "name": "video_familia.mp4",
                "path": "/storage/emulated/0/DCIM/Camera/video_familia.mp4",
                "size": 10485760,
                "type": "video",
                "extension": "mp4",
                "modified": datetime.now().isoformat()
            },
            {
                "name": "whatsapp_img.jpg",
                "path": "/storage/emulated/0/WhatsApp/Media/WhatsApp Images/whatsapp_img.jpg",
                "size": 1024000,
                "type": "image",
                "extension": "jpg",
                "modified": datetime.now().isoformat()
            }
        ]
    }
    
    try:
        response = requests.post(
            f"{SERVER_URL}/api/files",
            json=files_data,
            headers={"Content-Type": "application/json"}
        )
        
        if response.status_code in [200, 201]:
            print("✅ Arquivos enviados com sucesso!")
            print(f"   {response.json()}")
            return True
        else:
            print(f"❌ Erro ao enviar arquivos: {response.status_code}")
            print(f"   {response.text}")
            return False
    except Exception as e:
        print(f"❌ Erro ao enviar arquivos: {e}")
        return False

def test_send_device_info():
    """Testa envio de informações do dispositivo"""
    print("\n📱 Testando envio de informações do dispositivo...")
    
    device_info = {
        "deviceId": DEVICE_ID,
        "total_files": 150,
        "total_images": 80,
        "total_videos": 20,
        "total_documents": 30,
        "total_size_mb": 2500.5,
        "total_gb": 64,
        "available_gb": 12.5,
        "used_gb": 51.5,
        "path": "/storage/emulated/0"
    }
    
    try:
        response = requests.post(
            f"{SERVER_URL}/api/device-info",
            json=device_info,
            headers={"Content-Type": "application/json"}
        )
        
        if response.status_code in [200, 201]:
            print("✅ Informações do dispositivo enviadas!")
            print(f"   {response.json()}")
            return True
        else:
            print(f"❌ Erro ao enviar info: {response.status_code}")
            print(f"   {response.text}")
            return False
    except Exception as e:
        print(f"❌ Erro ao enviar info: {e}")
        return False

def test_get_files():
    """Testa recuperação de arquivos"""
    print("\n📋 Testando recuperação de arquivos...")
    
    try:
        response = requests.get(f"{SERVER_URL}/api/device/{DEVICE_ID}/files?limit=10")
        
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Arquivos recuperados: {data['count']}")
            if data['files']:
                print("   Primeiros arquivos:")
                for file in data['files'][:3]:
                    print(f"   - {file['name']} ({file['type']}) - {file['size']} bytes")
            return True
        else:
            print(f"❌ Erro ao recuperar arquivos: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Erro ao recuperar arquivos: {e}")
        return False

def test_get_stats():
    """Testa recuperação de estatísticas"""
    print("\n📊 Testando recuperação de estatísticas...")
    
    try:
        response = requests.get(f"{SERVER_URL}/api/device/{DEVICE_ID}/file-stats")
        
        if response.status_code == 200:
            data = response.json()
            print("✅ Estatísticas recuperadas:")
            stats = data.get('stats', {})
            print(f"   Total: {stats.get('total', 0)} arquivos")
            print(f"   Imagens: {stats.get('images', 0)}")
            print(f"   Vídeos: {stats.get('videos', 0)}")
            print(f"   Documentos: {stats.get('documents', 0)}")
            print(f"   Tamanho: {stats.get('totalSizeMB', 0)} MB")
            return True
        else:
            print(f"❌ Erro ao recuperar stats: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Erro ao recuperar stats: {e}")
        return False

def main():
    """Executa todos os testes"""
    print("=" * 60)
    print("🧪 TESTE DO SISTEMA DE COLETA DE ARQUIVOS")
    print("=" * 60)
    
    results = []
    
    # Teste 1: Servidor rodando
    results.append(("Servidor Online", test_health()))
    
    if results[0][1]:  # Se servidor estiver rodando
        # Teste 2: Enviar arquivos
        results.append(("Enviar Arquivos", test_send_files()))
        
        # Teste 3: Enviar info do dispositivo
        results.append(("Enviar Device Info", test_send_device_info()))
        
        # Teste 4: Recuperar arquivos
        results.append(("Recuperar Arquivos", test_get_files()))
        
        # Teste 5: Recuperar estatísticas
        results.append(("Recuperar Estatísticas", test_get_stats()))
    
    # Resumo
    print("\n" + "=" * 60)
    print("📊 RESUMO DOS TESTES")
    print("=" * 60)
    
    passed = sum(1 for _, result in results if result)
    total = len(results)
    
    for test_name, result in results:
        status = "✅ PASSOU" if result else "❌ FALHOU"
        print(f"{test_name:.<40} {status}")
    
    print("=" * 60)
    print(f"Total: {passed}/{total} testes passaram")
    
    if passed == total:
        print("\n🎉 TODOS OS TESTES PASSARAM! Sistema funcionando perfeitamente.")
        print("\n📱 Próximos passos:")
        print("1. Acesse o painel admin: http://localhost:3000")
        print("2. Selecione o dispositivo 'teste_device_123'")
        print("3. Veja os arquivos na aba 'Arquivos'")
        print("4. Veja as fotos na aba 'Fotos'")
    else:
        print("\n⚠️  Alguns testes falharam. Verifique:")
        print("1. Se o servidor está rodando (node backend/server.js)")
        print("2. Se a porta 3000 está disponível")
        print("3. Se há erros no console do servidor")
    
    print("=" * 60)

if __name__ == "__main__":
    main()
