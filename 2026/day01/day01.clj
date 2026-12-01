(def input (slurp "test_input.txt"))

(defn count_occurences [m k]
  (update m k (fn [x] (if (nil? x) 1 (inc x)))))

(def counts (as-> input $
                (clojure.string/split $ #"\r\n")
                (reduce count_occurences {} $)))

(def highest-count (->> counts
            (sort-by val >)
            (take 3)
            (map key)))


(def lowest-count (->> counts
            (sort-by val <)
            (take 3)
            (map key)))

(defn result [values]
  (reduce (fn [r k] (* r (Integer/parseInt k))) 1 values))

(println "part 01" (result highest-count))
(println "part 02" (result lowest-count))

