# Service de cache Redis pour améliorer les performances
class CacheService
  def initialize
    @redis = Redis.new(url: ENV['REDIS_URL'] || 'redis://localhost:6379/0')
  rescue Redis::CannotConnectError => e
    puts "Redis non disponible, cache désactivé: #{e.message}"
    @redis = nil
  end
  
  # Récupérer une valeur du cache
  def get(key)
    return nil unless @redis
    
    value = @redis.get(key)
    value ? JSON.parse(value) : nil
  rescue => e
    puts "Erreur de lecture du cache: #{e.message}"
    nil
  end
  
  # Stocker une valeur dans le cache
  def set(key, value, ttl = 3600)
    return false unless @redis
    
    @redis.setex(key, ttl, value.to_json)
    true
  rescue => e
    puts "Erreur d'écriture dans le cache: #{e.message}"
    false
  end
  
  # Supprimer une valeur du cache
  def delete(key)
    return false unless @redis
    
    @redis.del(key)
    true
  rescue => e
    puts "Erreur de suppression du cache: #{e.message}"
    false
  end
  
  # Vider tout le cache
  def flush
    return false unless @redis
    
    @redis.flushdb
    true
  rescue => e
    puts "Erreur de vidage du cache: #{e.message}"
    false
  end
  
  # Vérifier si le cache est disponible
  def available?
    !@redis.nil?
  end
end

# Instance singleton du cache
$cache = CacheService.new
