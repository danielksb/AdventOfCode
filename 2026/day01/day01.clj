(def input (slurp "input.txt"))

(defn count_occurrences [m k]
  (update m k (fn [x] (if (nil? x) 1 (inc x)))))

(def counts (as-> input $
                (clojure.string/split $ #"\n")
                (reduce count_occurrences {} $)
                (sort-by val > $)
                (map (comp Integer/parseInt key) $)))

(defn take-last [n coll]
  (drop (- (count coll) n) coll))

(println "part 01" (->> counts (take 3) (reduce * 1)))
(println "part 02" (->> counts (take-last 3) (reduce * 1)))
