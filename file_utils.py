"""
Utilitários para listar e obter informações de arquivos do dispositivo Android
"""
import logging

logger = logging.getLogger(__name__)

try:
    from android.permissions import request_permissions, Permission, check_permission
    ANDROID_AVAILABLE = True
except ImportError:
    ANDROID_AVAILABLE = False
    logger.warning("Android permissions não disponível")

def get_device_files():
    """
    Lista todos os arquivos importantes do dispositivo Android
    Retorna uma lista de dicionários com informações dos arquivos
    """
    if not ANDROID_AVAILABLE:
        logger.warning("Android não disponível - retornando lista vazia")
        return []

    try:
        from jnius import autoclass
        import os
        
        # Importar classes Android necessárias
        Environment = autoclass('android.os.Environment')
        File = autoclass('java.io.File')
        
        files_list = []
        
        # Verificar se o storage externo está disponível
        if Environment.getExternalStorageState() != Environment.MEDIA_MOUNTED:
            logger.warning("Storage externo não montado")
            return []
        
        # Diretórios principais para scanear
        directories = [
            Environment.DIRECTORY_DOWNLOADS,
            Environment.DIRECTORY_DCIM,
            Environment.DIRECTORY_PICTURES,
            Environment.DIRECTORY_DOCUMENTS,
            Environment.DIRECTORY_MOVIES,
        ]
        
        # Adicionar diretório do WhatsApp se existir
        external_storage = Environment.getExternalStorageDirectory().getAbsolutePath()
        whatsapp_dirs = [
            os.path.join(external_storage, 'WhatsApp', 'Media', 'WhatsApp Images'),
            os.path.join(external_storage, 'WhatsApp', 'Media', 'WhatsApp Video'),
            os.path.join(external_storage, 'WhatsApp', 'Media', 'WhatsApp Documents'),
        ]
        
        # Scanear cada diretório
        for directory_type in directories:
            try:
                dir_path = Environment.getExternalStoragePublicDirectory(directory_type)
                if dir_path and dir_path.exists():
                    scan_directory(dir_path, files_list, max_depth=2)
            except Exception as e:
                logger.error(f"Erro ao scanear {directory_type}: {e}")
        
        # Scanear WhatsApp
        for whatsapp_dir in whatsapp_dirs:
            try:
                dir_file = File(whatsapp_dir)
                if dir_file.exists():
                    scan_directory(dir_file, files_list, max_depth=1)
            except Exception as e:
                logger.error(f"Erro ao scanear WhatsApp {whatsapp_dir}: {e}")
        
        logger.info(f"Total de arquivos coletados: {len(files_list)}")
        return files_list
    
    except Exception as e:
        logger.error(f"Erro ao listar arquivos do dispositivo: {e}")
        return []

def scan_directory(directory, files_list, current_depth=0, max_depth=2):
    """
    Scanear um diretório recursivamente e adicionar arquivos à lista
    """
    if current_depth > max_depth:
        return
    
    try:
        from jnius import autoclass
        File = autoclass('java.io.File')
        
        # Converter para File se necessário
        if not isinstance(directory, File):
            directory = File(str(directory))
        
        if not directory.exists() or not directory.isDirectory():
            return
        
        # Listar arquivos do diretório
        files = directory.listFiles()
        if not files:
            return
        
        for file in files:
            try:
                if file.isDirectory():
                    # Recursão para subdiretórios
                    scan_directory(file, files_list, current_depth + 1, max_depth)
                else:
                    # Adicionar informações do arquivo
                    file_info = {
                        'name': file.getName(),
                        'path': file.getAbsolutePath(),
                        'size': file.length(),
                        'modified': file.lastModified(),
                        'extension': get_file_extension(file.getName()),
                        'type': get_file_type(file.getName())
                    }
                    files_list.append(file_info)
            except Exception as e:
                logger.error(f"Erro ao processar arquivo: {e}")
                continue
    
    except Exception as e:
        logger.error(f"Erro ao scanear diretório: {e}")

def get_file_extension(filename):
    """Obter extensão do arquivo"""
    try:
        if '.' in filename:
            return filename.rsplit('.', 1)[-1].lower()
        return ''
    except:
        return ''

def get_file_type(filename):
    """Determinar tipo do arquivo baseado na extensão"""
    extension = get_file_extension(filename)
    
    image_extensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic']
    video_extensions = ['mp4', 'avi', 'mov', 'mkv', 'flv', '3gp', 'webm']
    document_extensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt']
    audio_extensions = ['mp3', 'wav', 'ogg', 'aac', 'm4a', 'flac']
    
    if extension in image_extensions:
        return 'image'
    elif extension in video_extensions:
        return 'video'
    elif extension in document_extensions:
        return 'document'
    elif extension in audio_extensions:
        return 'audio'
    else:
        return 'other'

def get_storage_info():
    """Obter informações sobre o armazenamento do dispositivo"""
    if not ANDROID_AVAILABLE:
        return {}
    
    try:
        from jnius import autoclass
        Environment = autoclass('android.os.Environment')
        StatFs = autoclass('android.os.StatFs')
        
        external_storage = Environment.getExternalStorageDirectory()
        stat = StatFs(external_storage.getAbsolutePath())
        
        # Obter espaço disponível e total
        block_size = stat.getBlockSizeLong()
        total_blocks = stat.getBlockCountLong()
        available_blocks = stat.getAvailableBlocksLong()
        
        total_size = (total_blocks * block_size) / (1024 * 1024 * 1024)  # GB
        available_size = (available_blocks * block_size) / (1024 * 1024 * 1024)  # GB
        
        return {
            'total_gb': round(total_size, 2),
            'available_gb': round(available_size, 2),
            'used_gb': round(total_size - available_size, 2),
            'path': external_storage.getAbsolutePath()
        }
    
    except Exception as e:
        logger.error(f"Erro ao obter info de armazenamento: {e}")
        return {}

# Funções dummy para compatibilidade
def list_files():
    """Função legada - usar get_device_files() ao invés"""
    files = get_device_files()
    return [f['name'] for f in files]
